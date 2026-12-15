import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../data/model.dart';
import '../data/unit_ops.dart';
import 'cloud_api.dart';
import 'records.dart';

enum Connection { online, offline }

@immutable
class SyncStatus {
  const SyncStatus({this.connection = Connection.online, this.pending = 0, this.conflicts = 0});

  final Connection connection;
  final int pending;
  final int conflicts;

  @override
  bool operator ==(Object other) =>
      other is SyncStatus && other.connection == connection && other.pending == pending && other.conflicts == conflicts;

  @override
  int get hashCode => Object.hash(connection, pending, conflicts);

  @override
  String toString() => 'SyncStatus($connection, pending: $pending, conflicts: $conflicts)';
}

sealed class SyncEvent {}

class WentOffline extends SyncEvent {}

class BackOnline extends SyncEvent {
  BackOnline(this.synced);

  /// Rows pushed in the round that found the server again.
  final int synced;
}

/// The project's settings were changed on another device and are now applied here.
class DefinitionChanged extends SyncEvent {}

/// A save that needs the server could not reach it. [keptOnDevice]: the change is saved on this device and
/// will upload later.
class NeedsConnection implements Exception {
  NeedsConnection({this.keptOnDevice = false, this.result});
  final bool keptOnDevice;

  /// What the change returned, when it was kept on the device.
  final Object? result;

  @override
  String toString() => keptOnDevice
      ? "Saved on this phone. It will upload when you're back online."
      : "You're offline. Saving needs a connection.";
}

/// A phone save that is on the phone while the reachable server did not take it: it refused ([reason]), or
/// the change ran into a conflict. It stays pending.
class NotUploaded implements Exception {
  NotUploaded(this.reason, {this.result});
  final String? reason;
  final Object? result;

  @override
  String toString() => 'Saved on this phone, but the server did not take it yet'
      '${reason == null ? '.' : ': $reason'}';
}

const settingsClash = 'Settings were changed on another device. Your change was not saved.';

/// Keeps a team project's local copy in step with the team server. The UI writes to the local store (through
/// [write] in a team project) and reads from it; this engine pushes pending rows, pulls remote changes and
/// records conflicts for the user.
class SyncEngine {
  SyncEngine(this.store, this.api, {this.period = const Duration(seconds: 30), this.allowOffline = true});

  final LocalStore store;
  final CloudApi api;
  final Duration period;

  /// false on phones: a save needs the server.
  final bool allowOffline;

  /// Each pull starts this much before the last one, so rows committed late with an earlier time are not missed.
  static const pullOverlap = Duration(minutes: 1);

  final _status = ValueNotifier(const SyncStatus());
  final _problem = ValueNotifier<String?>(null);
  final _events = StreamController<SyncEvent>.broadcast();
  StreamSubscription<void>? _remote;
  Timer? _timer;
  bool _offline = false;
  Future<void>? _running;
  Completer<void>? _followUp;
  bool _disposed = false;

  ValueListenable<SyncStatus> get status => _status;

  /// Why the last round stopped (the server refused something), or null.
  ValueListenable<String?> get problem => _problem;
  Stream<SyncEvent> get events => _events.stream;
  String get _p => store.cloudId!;

  /// Syncs now, then on every remote change and every [period].
  Future<void> start() async {
    await syncNow();
    _remote ??= api.remoteChanges(_p).listen((_) => syncNow(), onError: (_) {});
    _timer ??= Timer.periodic(period, (_) => syncNow());
  }

  void _goOffline() {
    if (_offline || _disposed) return;
    _offline = true;
    _events.add(WentOffline());
  }

  Future<int> _pendingCount() async => (await store.pendingUnits()).length + (await store.pendingTeeth()).length;

  /// Local revision of every pending row.
  Future<Map<String, int>> _pendingVersions() async => {
        for (final u in await store.pendingUnits()) 'unit:${u.unit.id}': u.version,
        for (final t in await store.pendingTeeth()) 'tooth:${t.tooth.id}': t.version,
      };

  Future<void> _publish() async {
    if (_disposed) return;
    final pending = await _pendingCount();
    final conflicts = (await store.conflicts()).length;
    if (_disposed) return;
    _status.value = SyncStatus(
        connection: _offline ? Connection.offline : Connection.online, pending: pending, conflicts: conflicts);
  }

  Future<ProjectDef> _requireConnection() async {
    try {
      return await api.fetchDefinition(_p);
    } on CloudOffline {
      _goOffline();
      await _publish();
      throw NeedsConnection();
    }
  }

  /// Runs a local change. Desktop: syncs in the background. Phone: refuses when offline, and returns only once
  /// the change is on the server ([NeedsConnection] with keptOnDevice when it stayed on the phone).
  Future<T> write<T>(Future<T> Function() change) {
    // One write at a time, in the order they were made: a slow server check must not let a later edit land
    // before an earlier one.
    final run = _writes.then((_) => _write(change));
    _writes = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  Future<void> _writes = Future.value();

  Future<T> _write<T>(Future<T> Function() change) async {
    if (!allowOffline) await _requireConnection();
    final before = allowOffline ? const <String, int>{} : await _pendingVersions();
    final result = await change();
    await _publish();
    if (allowOffline) {
      unawaited(syncNow());
      return result;
    }
    await syncNow();
    if (_offline && await _pendingCount() > 0) throw NeedsConnection(keptOnDevice: true, result: result);
    final stuck = (await _pendingVersions())..removeWhere((row, version) => before[row] == version);
    if (stuck.isNotEmpty) {
      final clash = (await store.conflicts()).any((c) => stuck.containsKey('${c.kind}:${c.rowId}'));
      throw NotUploaded(clash ? 'see the conflicts at the top' : _problem.value, result: result);
    }
    return result;
  }

  /// Changes the shared settings (owner). Needs the server on every device. [localChange] changes only the
  /// settings; [afterAccepted] (e.g. removing a deleted label's values) runs only once the server took them.
  /// A clash with a change made elsewhere keeps the server's settings and throws [CloudDenied] with
  /// [settingsClash]; any other failure also puts the server's settings back.
  Future<void> changeDefinition(Future<void> Function() localChange,
      {Future<void> Function()? afterAccepted}) async {
    await _requireConnection();
    await localChange();
    try {
      switch (await api.updateDefinition(await store.definition(), baseVersion: store.defVersion)) {
        case PushOk(:final version):
          await store.setDefVersion(version);
          await afterAccepted?.call();
          if (afterAccepted != null) unawaited(syncNow());
        case PushConflict(:final server):
          await store.replaceDefinition(ProjectDef.fromJson(server));
          _events.add(DefinitionChanged());
          throw const CloudDenied(settingsClash);
        case CodeTaken() || UnitMissing() || HasTeeth():
          break;
      }
    } on CloudOffline {
      // The change stays only here: the next round takes the server's settings back.
      await store.setDefVersion(0);
      _goOffline();
      await _publish();
      throw NeedsConnection();
    } on CloudDenied catch (e) {
      if (e.message != settingsClash) await store.setDefVersion(0); // refused (role changed): undo on next round
      rethrow;
    }
  }

  /// One full round, or a wait for the next one if a round is running.
  Future<void> syncNow() async {
    if (_disposed) return;
    if (_running != null) {
      _followUp ??= Completer<void>();
      return _followUp!.future;
    }
    final run = _round();
    _running = run;
    try {
      await run;
    } finally {
      _running = null;
    }
    final waiting = _followUp;
    _followUp = null;
    if (waiting == null) return;
    try {
      if (!_disposed) await syncNow();
    } finally {
      waiting.complete();
    }
  }

  Future<void> _round() async {
    try {
      final def = await api.fetchDefinition(_p);
      if (def.version > store.defVersion) {
        await store.replaceDefinition(def);
        if (!_disposed) _events.add(DefinitionChanged());
      }
      final (pushed, refused) = await _pushPending();
      if (_disposed) return;

      final since = await store.lastPull();
      final changes = await api.changesSince(_p, since?.subtract(pullOverlap));
      for (final u in changes.units) {
        if (!await store.applyRemoteUnit(u) && u.version > await store.baseVersion('unit', u.unit.id)) {
          await store.addConflict('unit', u.unit.id, 'edited', u.toJson());
        }
      }
      for (final t in changes.teeth) {
        if (!await store.applyRemoteTooth(t) && t.version > await store.baseVersion('tooth', t.tooth.id)) {
          await store.addConflict('tooth', t.tooth.id, 'edited', t.toJson());
        }
      }
      final latest = changes.latest;
      if (latest != null && (since == null || latest.isAfter(since))) await store.setLastPull(latest);

      if (_offline && !_disposed) {
        _offline = false;
        _events.add(BackOnline(pushed));
      }
      if (!_disposed) _problem.value = refused;
    } on CloudOffline {
      _goOffline();
    } on CloudDenied catch (e) {
      if (!_disposed) _problem.value = e.message;
    } catch (e) {
      // Never let a timer- or realtime-triggered round crash the app.
      if (!_disposed) _problem.value = 'Sync error: $e';
    } finally {
      await _publish();
    }
  }

  /// Live units, then teeth, then deleted units (so a unit's tooth deletions are on the server before the
  /// unit's own). Rows waiting in a conflict stay put. Returns rows accepted and the last refusal.
  Future<(int, String?)> _pushPending() async {
    final waiting = {for (final c in await store.conflicts()) '${c.kind}:${c.rowId}'};
    var pushed = 0;
    String? refused;
    final units = await store.pendingUnits();
    final pushedUnits = await _pushUnits(units.where((r) => !r.deleted), waiting);
    pushed += pushedUnits.$1;
    refused = pushedUnits.$2 ?? refused;
    for (final r in await store.pendingTeeth()) {
      if (_disposed) break;
      final id = r.tooth.id;
      if (waiting.contains('tooth:$id') || waiting.contains('unit:${r.tooth.unitId}')) continue;
      try {
        switch (await api.pushTooth(_p, r, baseVersion: await store.baseVersion('tooth', id))) {
          case PushOk(:final version):
            await store.markSynced('tooth', id, version, pushedVersion: r.version);
            pushed++;
          case PushConflict(:final server):
            await store.addConflict('tooth', id, 'edited', server);
          case UnitMissing() || CodeTaken() || HasTeeth():
            break; // its unit is not on the server yet, or was deleted there: the next round asks
        }
      } on CloudDenied catch (e) {
        refused = e.message;
      }
    }
    final gone = await _pushUnits(units.where((r) => r.deleted), waiting);
    return (pushed + gone.$1, gone.$2 ?? refused);
  }

  Future<(int, String?)> _pushUnits(Iterable<UnitRecord> units, Set<String> waiting) async {
    var pushed = 0;
    String? refused;
    for (final r in units) {
      if (_disposed) break;
      final id = r.unit.id;
      if (waiting.contains('unit:$id')) continue;
      try {
        switch (await api.pushUnit(_p, r, baseVersion: await store.baseVersion('unit', id))) {
          case PushOk(:final version):
            await store.markSynced('unit', id, version, pushedVersion: r.version);
            pushed++;
          case PushConflict(:final server):
            await store.addConflict('unit', id, 'edited', server);
          case CodeTaken(:final existing):
            await store.addConflict('unit', id, 'code_taken', existing.toJson());
          case HasTeeth(:final server):
            await store.addConflict('unit', id, 'has_teeth', server);
          case UnitMissing():
            break;
        }
      } on CloudDenied catch (e) {
        refused = e.message;
      }
    }
    return (pushed, refused);
  }

  /// Settles an 'edited', 'deleted' or 'has_teeth' conflict: this device's version, or the server's.
  /// For 'has_teeth' (this device deleted a unit the other device added teeth to): keepMine deletes the unit
  /// and every tooth in it; otherwise the unit comes back with the teeth added elsewhere.
  Future<void> resolve(SyncConflict c, {required bool keepMine}) async {
    if (c.reason == 'code_taken') throw ArgumentError('Use resolveCodeTaken');
    if (c.reason == 'has_teeth') {
      keepMine ? await store.deleteUnit(c.rowId) : await store.undeleteUnit(c.rowId);
      await store.removeConflict(c.kind, c.rowId);
      await _publish();
      return;
    }
    final isUnit = c.kind == 'unit';
    final serverVersion = (c.server['version'] as num).toInt();
    if (keepMine) {
      final PushResult result;
      final int mineVersion;
      if (isUnit) {
        final mine = (await store.unitRecord(c.rowId))!;
        mineVersion = mine.version;
        result = await api.pushUnit(_p, mine, baseVersion: serverVersion);
      } else {
        final mine = (await store.toothRecord(c.rowId))!;
        mineVersion = mine.version;
        result = await api.pushTooth(_p, mine, baseVersion: serverVersion);
      }
      switch (result) {
        case PushOk(:final version):
          await store.markSynced(c.kind, c.rowId, version, pushedVersion: mineVersion);
          await store.removeConflict(c.kind, c.rowId);
        case PushConflict(:final server):
          await store.addConflict(c.kind, c.rowId, 'edited', server); // changed again meanwhile: ask again
        case CodeTaken(:final existing):
          await store.addConflict(c.kind, c.rowId, 'code_taken', existing.toJson());
        case HasTeeth(:final server):
          await store.addConflict(c.kind, c.rowId, 'has_teeth', server);
        case UnitMissing():
          break; // the tooth's unit is gone: the conflict stays
      }
    } else if (isUnit) {
      final server = UnitRecord.fromJson(c.server);
      if (server.deleted) {
        for (final t in await store.teethOf(c.rowId)) {
          await store.baseVersion('tooth', t.id) == 0 ? await store.discardTooth(t.id) : await store.deleteTooth(t.id);
        }
      }
      await store.applyRemoteUnit(server, force: true);
      await store.removeConflict(c.kind, c.rowId);
    } else {
      await store.applyRemoteTooth(ToothRecord.fromJson(c.server), force: true);
      await store.removeConflict(c.kind, c.rowId);
    }
    await _publish();
  }

  /// Labels that differ between this device's unit and the server's unit holding the same code.
  Future<List<LabelConflict>> codeTakenClashes(SyncConflict c) async {
    final theirs = UnitRecord.fromJson(c.server).unit;
    final mine = (await store.unitById(c.rowId))!;
    return [
      for (final e in mine.labels.entries)
        if (e.value.isNotEmpty && (theirs.labels[e.key] ?? '').isNotEmpty && theirs.labels[e.key] != e.value)
          LabelConflict(e.key, e.value, theirs.labels[e.key]!),
    ];
  }

  /// Settles a 'code_taken' conflict: rename this device's unit to [renameTo], or merge it into the server's
  /// individual ([resolved] settles label clashes). Merging into an isolated tooth is refused.
  Future<void> resolveCodeTaken(SyncConflict c, {String? renameTo, Map<String, String> resolved = const {}}) async {
    final theirs = UnitRecord.fromJson(c.server);
    if (renameTo == null && theirs.unit.kind != UnitKind.individual) {
      throw ArgumentError('Teeth can only be merged into an individual. Rename this one instead.');
    }
    if (renameTo != null) {
      await store.renameUnit(c.rowId, renameTo);
    } else {
      // The snapshot in the conflict may be old: a copy pulled since is newer and is the one to merge into.
      final here = await store.unitRecord(theirs.unit.id);
      if (here == null || here.version < theirs.version || here.deleted) {
        await store.applyRemoteUnit(theirs, force: true);
      }
      await store.mergeUnits(c.rowId, theirs.unit.id, resolved: resolved);
    }
    await store.removeConflict('unit', c.rowId);
    await _publish();
  }

  Future<void> dispose() async {
    _disposed = true;
    _timer?.cancel();
    await _remote?.cancel();
    await _running;
    await _events.close();
    _status.dispose();
    _problem.dispose();
  }
}
