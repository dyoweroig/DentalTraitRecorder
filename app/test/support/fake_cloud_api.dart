import 'dart:async';
import 'dart:convert';

import 'package:dental_trait_recorder/cloud/cloud_api.dart';
import 'package:dental_trait_recorder/cloud/records.dart';

/// In-memory stand-in for a team's Supabase project, shared by several [FakeCloudApi] clients (one per
/// simulated device). Mirrors the rules in supabase/migrations/001_init.sql.
class FakeServer {
  final defs = <String, ProjectDef>{};
  final members = <String, Map<String, String>>{};
  final units = <String, Map<String, (UnitRecord, DateTime)>>{};
  final teeth = <String, Map<String, (ToothRecord, DateTime)>>{};
  final _changes = StreamController<String>.broadcast();
  var _tick = 0;

  DateTime now() => DateTime.utc(2026, 1, 1).add(Duration(seconds: ++_tick));

  void _changed(String p) => _changes.add(p);

  List<UnitRecord> liveUnits(String p) => [
        for (final r in (units[p] ?? {}).values)
          if (!r.$1.deleted) r.$1,
      ];

  List<ToothRecord> liveTeeth(String p) => [
        for (final r in (teeth[p] ?? {}).values)
          if (!r.$1.deleted) r.$1,
      ];

  UnitRecord? holderOf(String p, String code, String exceptId) {
    final c = code.trim().toLowerCase();
    for (final u in liveUnits(p)) {
      if (u.unit.id != exceptId && u.unit.code.trim().toLowerCase() == c) return u;
    }
    return null;
  }

  void putUnit(String p, UnitRecord r, int version) {
    units.putIfAbsent(p, () => {})[r.unit.id] = (
      UnitRecord(
          unit: r.unit, createdBy: r.createdBy, createdAt: r.createdAt, modifiedAt: r.modifiedAt, version: version,
          deleted: r.deleted),
      now()
    );
    _changed(p);
  }

  void putTooth(String p, ToothRecord r, int version) {
    teeth.putIfAbsent(p, () => {})[r.tooth.id] = (
      ToothRecord(
          tooth: r.tooth, createdBy: r.createdBy, createdAt: r.createdAt, modifiedAt: r.modifiedAt, version: version,
          deleted: r.deleted),
      now()
    );
    _changed(p);
  }
}

String _content(Map<String, Object?> j) => jsonEncode({
      for (final k in j.keys.toList()..sort())
        if (!const {'version', 'created_by', 'created_at', 'modified_at', 'updated_at', 'project_id'}.contains(k))
          k: j[k],
    });

class FakeCloudApi implements CloudApi {
  FakeCloudApi(this.server, String email) : email = email.toLowerCase();

  final FakeServer server;
  final String email;

  /// Every call throws [CloudOffline] while true.
  bool offline = false;

  /// When set, createProject throws [CloudOffline] once this many calls have succeeded.
  int? failCreateAfter;

  /// Runs inside every createProject call, with the number of earlier ones (the user working meanwhile).
  Future<void> Function(int earlier)? onCreate;

  /// When set, the server refuses every push of a unit or tooth with this message.
  String? refusePushes;
  var _creates = 0;

  /// When set, the server becomes unreachable once this many calls have gone through.
  int? offlineAfter;
  var _calls = 0;

  /// Calls that went through so far.
  int get calls => _calls;

  void _online() {
    if (offlineAfter != null && _calls >= offlineAfter!) offline = true;
    if (offline) throw const CloudOffline();
    _calls++;
  }

  String? _role(String p) => server.members[p]?[email];

  void _require(String p, Set<String> allowed) {
    final r = _role(p);
    if (r == null || !allowed.contains(r)) throw const CloudDenied('You do not have permission for this project');
  }

  static const _any = {'owner', 'editor', 'viewer'};
  static const _writers = {'owner', 'editor'};

  @override
  Future<List<CloudProject>> listProjects() async {
    _online();
    return [
      for (final e in server.members.entries)
        if (e.value[email] != null) CloudProject(e.key, server.defs[e.key]!.name, e.value[email]!),
    ]..sort((a, b) => a.name.compareTo(b.name));
  }

  /// When set, the next fetchDefinition waits this long first (to reorder concurrent calls).
  Duration? nextFetchDelay;

  @override
  Future<ProjectDef> fetchDefinition(String projectId) async {
    final delay = nextFetchDelay;
    nextFetchDelay = null;
    if (delay != null) await Future<void>.delayed(delay);
    _online();
    _require(projectId, _any);
    return server.defs[projectId]!;
  }

  @override
  Future<void> createProject(ProjectDef def,
      {List<UnitRecord> units = const [], List<ToothRecord> teeth = const []}) async {
    _online();
    if (failCreateAfter != null && _creates >= failCreateAfter!) throw const CloudOffline();
    await onCreate?.call(_creates);
    _creates++;
    final p = def.id;
    bool elsewhere<V>(Map<String, Map<String, V>> byProject, String id) =>
        byProject.entries.any((e) => e.key != p && e.value.containsKey(id));
    if (units.any((u) => elsewhere(server.units, u.unit.id)) || teeth.any((t) => elsewhere(server.teeth, t.tooth.id))) {
      throw const CloudDenied('A unit or tooth in this upload belongs to another project');
    }
    if (server.defs.containsKey(p)) {
      _require(p, {'owner'});
    } else {
      server.defs[p] = ProjectDef(id: p, name: def.name, labels: def.labels, activeTraits: def.activeTraits, version: 1);
      server.members[p] = {email: 'owner'};
    }
    for (final u in units) {
      if ((server.units[p] ?? {}).containsKey(u.unit.id)) continue;
      if (!u.deleted && server.holderOf(p, u.unit.code, u.unit.id) != null) {
        throw const CloudDenied('duplicate key value violates unique constraint "units_live_code"');
      }
      server.putUnit(p, u, 1);
    }
    for (final t in teeth) {
      if ((server.teeth[p] ?? {}).containsKey(t.tooth.id)) continue;
      if (!(server.units[p] ?? {}).containsKey(t.tooth.unitId)) {
        throw const CloudDenied('insert on table "teeth" violates foreign key constraint');
      }
      server.putTooth(p, t, 1);
    }
  }

  @override
  Future<PushResult> updateDefinition(ProjectDef def, {required int baseVersion}) async {
    _online();
    _require(def.id, {'owner'});
    final cur = server.defs[def.id]!;
    if (cur.version != baseVersion) return PushConflict(cur.toJson());
    server.defs[def.id] = ProjectDef(
        id: def.id, name: def.name, labels: def.labels, activeTraits: def.activeTraits, version: cur.version + 1);
    server._changed(def.id);
    return PushOk(cur.version + 1);
  }

  @override
  Future<PushResult> pushUnit(String projectId, UnitRecord u, {required int baseVersion}) async {
    _online();
    if (refusePushes != null) throw CloudDenied(refusePushes!);
    _require(projectId, _writers);
    final cur = server.units[projectId]?[u.unit.id]?.$1;
    final holder = u.deleted ? null : server.holderOf(projectId, u.unit.code, u.unit.id);
    if (cur == null) {
      if (holder != null) return CodeTaken(holder);
      server.putUnit(projectId, u, 1);
      return PushOk(1);
    }
    final base = baseVersion == 0 ? 1 : baseVersion;
    if (cur.version != base) {
      if (_content(cur.toJson()) == _content(u.toJson())) return PushOk(cur.version);
      return PushConflict(cur.toJson());
    }
    if (holder != null) return CodeTaken(holder);
    if (u.deleted && !cur.deleted && server.liveTeeth(projectId).any((t) => t.tooth.unitId == u.unit.id)) {
      return HasTeeth(cur.toJson());
    }
    server.putUnit(projectId, u, cur.version + 1);
    return PushOk(cur.version + 1);
  }

  @override
  Future<PushResult> pushTooth(String projectId, ToothRecord t, {required int baseVersion}) async {
    _online();
    if (refusePushes != null) throw CloudDenied(refusePushes!);
    _require(projectId, _writers);
    final unit = server.units[projectId]?[t.tooth.unitId]?.$1;
    if (unit == null || (unit.deleted && !t.deleted)) return UnitMissing();
    final cur = server.teeth[projectId]?[t.tooth.id]?.$1;
    if (cur == null) {
      server.putTooth(projectId, t, 1);
      return PushOk(1);
    }
    final base = baseVersion == 0 ? 1 : baseVersion;
    if (cur.version != base) {
      if (_content(cur.toJson()) == _content(t.toJson())) return PushOk(cur.version);
      return PushConflict(cur.toJson());
    }
    server.putTooth(projectId, t, cur.version + 1);
    return PushOk(cur.version + 1);
  }

  @override
  Future<Changes> changesSince(String projectId, DateTime? since) async {
    _online();
    // Row Level Security hides the rows from a non-member; it does not refuse the read.
    if (_role(projectId) == null) return (units: const <UnitRecord>[], teeth: const <ToothRecord>[], latest: null);
    bool after(DateTime t) => since == null || t.isAfter(since);
    final us = [for (final r in (server.units[projectId] ?? {}).values) if (after(r.$2)) r];
    final ts = [for (final r in (server.teeth[projectId] ?? {}).values) if (after(r.$2)) r];
    DateTime? latest;
    for (final t in [...us.map((r) => r.$2), ...ts.map((r) => r.$2)]) {
      if (latest == null || t.isAfter(latest)) latest = t;
    }
    us.sort((a, b) => a.$2.compareTo(b.$2));
    ts.sort((a, b) => a.$2.compareTo(b.$2));
    return (units: [for (final r in us) r.$1], teeth: [for (final r in ts) r.$1], latest: latest);
  }

  @override
  Stream<void> remoteChanges(String projectId) =>
      server._changes.stream.where((p) => p == projectId).map((_) {});

  @override
  Future<String?> myRole(String projectId) async {
    _online();
    return _role(projectId);
  }

  @override
  Future<List<Member>> members(String projectId) async {
    _online();
    _require(projectId, _any);
    return [
      for (final e in (server.members[projectId] ?? {}).entries) (email: e.key, role: e.value),
    ]..sort((a, b) => a.email.compareTo(b.email));
  }

  @override
  Future<void> setMember(String projectId, String email, String role) async {
    _online();
    _require(projectId, {'owner'});
    final m = server.members[projectId]!;
    final key = email.trim().toLowerCase();
    if (m[key] == 'owner' && role != 'owner' && m.values.where((r) => r == 'owner').length == 1) {
      throw const CloudDenied('A project needs at least one owner');
    }
    m[key] = role;
  }

  @override
  Future<void> removeMember(String projectId, String email) async {
    _online();
    _require(projectId, {'owner'});
    final m = server.members[projectId]!;
    final key = email.trim().toLowerCase();
    if (m[key] == 'owner' && m.values.where((r) => r == 'owner').length == 1) {
      throw const CloudDenied('A project needs at least one owner');
    }
    m.remove(key);
  }
}
