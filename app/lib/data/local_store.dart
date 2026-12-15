import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' show OpenMode, SqliteException, sqlite3;
import 'package:uuid/uuid.dart';

import '../catalog/teeth.dart';
import '../cloud/records.dart';
import 'local_db.dart';
import 'model.dart';

const _uuid = Uuid();

/// A unit code already used in the project.
class DuplicateUnitCode implements Exception {
  DuplicateUnitCode(this.code);
  final String code;

  @override
  String toString() => 'ID already used: $code';
}

/// The file is locked by another program.
class ProjectInUse implements Exception {
  @override
  String toString() => 'Another program is using this file. Close it there and try again.';
}

/// The file is not a DTR project, or it is damaged.
class NotAProject implements Exception {
  @override
  String toString() => 'This file is not a Dental Trait Recorder project, or it is damaged.';
}

/// Looks inside [file] without writing to it (opening it with Drift would create missing tables).
void _checkProject(File file) {
  const magic = 'SQLite format 3\x00';
  final f = file.openSync();
  final List<int> head;
  try {
    head = f.readSync(magic.length);
  } finally {
    f.closeSync();
  }
  if (String.fromCharCodes(head) != magic) throw NotAProject();
  // A save cut off by a crash leaves a journal beside the project. Opening the project repairs it, but a
  // read-only look cannot, so look at a copy.
  final journals = [
    for (final end in const ['-journal', '-wal'])
      if (File('${file.path}$end').existsSync()) end,
  ];
  if (journals.isEmpty) return _checkTables(file, OpenMode.readOnly);
  final temp = Directory.systemTemp.createTempSync('dtr_check');
  try {
    final copy = file.copySync('${temp.path}/p.sqlite');
    for (final end in journals) {
      File('${file.path}$end').copySync('${copy.path}$end');
    }
    _checkTables(copy, OpenMode.readWrite);
  } on FileSystemException {
    throw ProjectInUse();
  } finally {
    temp.deleteSync(recursive: true);
  }
}

void _checkTables(File file, OpenMode mode) {
  try {
    final db = sqlite3.open(file.path, mode: mode);
    try {
      final tables = {for (final r in db.select("SELECT name FROM sqlite_master WHERE type = 'table'")) r['name']};
      if (!tables.containsAll({'meta', 'label_defs', 'units', 'teeth'}) ||
          db.select('SELECT count(*) AS n FROM meta').first['n'] != 1 ||
          db.select('PRAGMA quick_check(1)').first.values.first != 'ok') {
        throw NotAProject();
      }
    } finally {
      db.close();
    }
  } on SqliteException catch (e) {
    throw e.resultCode == _busy || e.resultCode == _locked ? ProjectInUse() : NotAProject();
  }
}

const _busy = 5, _locked = 6;

/// A row that is on the server after an upload: the server version it is based on, and the local revision that
/// equals it (null when this device's content is newer).
typedef UploadedRow = ({int base, int? revision});

String _norm(String code) => code.trim().toLowerCase();

/// A server version waiting for the user's choice. [kind] 'unit' | 'tooth';
/// [reason] 'edited' | 'code_taken' | 'deleted'; [server] the server row as json.
class SyncConflict {
  const SyncConflict(this.kind, this.rowId, this.reason, this.server);

  final String kind;
  final String rowId;
  final String reason;
  final Map<String, Object?> server;
}

Map<String, Object> _scores(String json) =>
    (jsonDecode(json) as Map<String, dynamic>).map((k, v) => MapEntry(k, v as Object));

/// One project = one SQLite file.
class LocalStore {
  LocalStore._(this.db, this.file, this._meta, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final LocalDb db;
  final File file;
  MetaData _meta;
  final DateTime Function() _now;
  final _changes = StreamController<void>.broadcast();

  static Future<LocalStore> create(File file, {required String name, required String observer,
      required List<LabelDef> labels, DateTime Function()? now}) async {
    final db = LocalDb(NativeDatabase(file));
    final meta = MetaData(id: _uuid.v4(), name: name, observer: observer, activeTraitsJson: '[]', defVersion: 0);
    await db.into(db.meta).insert(meta);
    final s = LocalStore._(db, file, meta, now: now);
    for (final l in labels) {
      await s.saveLabel(l);
    }
    return s;
  }

  /// Throws [NotAProject], leaving the file untouched, when it is something else or damaged.
  static Future<LocalStore> open(File file) async {
    _checkProject(file);
    final db = LocalDb(NativeDatabase(file));
    final meta = await db.select(db.meta).getSingle();
    return LocalStore._(db, file, meta);
  }

  Future<void> close() async {
    await _changes.close();
    await db.close();
  }

  String get projectId => _meta.id;
  String get projectName => _meta.name;
  String get observer => _meta.observer;
  Stream<void> get changes => _changes.stream;

  void _changed() {
    _revision++;
    if (!_changes.isClosed) _changes.add(null);
  }

  Future<void> _writeMeta(MetaData m) async {
    await db.update(db.meta).replace(m);
    _meta = m;
    _changed();
  }

  Future<void> rename(String name) => _writeMeta(_meta.copyWith(name: name));
  Future<void> setObserver(String observer) => _writeMeta(_meta.copyWith(observer: observer));

  /// Empty = every trait active.
  Set<String> get activeTraits => (jsonDecode(_meta.activeTraitsJson) as List).cast<String>().toSet();
  Future<void> setActiveTraits(Set<String> ids) =>
      _writeMeta(_meta.copyWith(activeTraitsJson: jsonEncode(ids.toList()..sort())));
  bool isActive(String traitId) => activeTraits.isEmpty || activeTraits.contains(traitId);

  // ----------------------------------------------------------------- backups

  int _revision = 0;

  /// Changes whenever this open project changes. Exact within one session; a newly opened project always
  /// counts as changed.
  Future<String> changeStamp() async => '${identityHashCode(this)}:$_revision';

  /// Writes a compact copy of the database to [target].
  Future<void> vacuumInto(File target) => db.customStatement('VACUUM INTO ?', [target.path]);

  /// Gives a restored copy its own identity, so its backups never mix with the original's.
  Future<void> setProjectId(String id) async {
    await db.customStatement('UPDATE meta SET id = ?', [id]);
    _meta = _meta.copyWith(id: id);
    _changed();
  }

  // ------------------------------------------------------------------ labels

  Future<List<LabelDef>> labels() async {
    final rows = await (db.select(db.labelDefs)
          ..where((l) => l.deleted.equals(false))
          ..orderBy([(l) => OrderingTerm(expression: l.sortOrder)]))
        .get();
    return [
      for (final r in rows)
        LabelDef(
          id: r.id,
          name: r.name,
          level: LabelLevel.values.byName(r.level),
          kind: LabelKind.values.byName(r.kind),
          options: (jsonDecode(r.optionsJson) as List).cast<String>(),
          required: r.required,
        ),
    ];
  }

  /// Adds the label, or updates it if its id exists.
  Future<void> saveLabel(LabelDef d) async {
    final existing = await (db.select(db.labelDefs)..where((l) => l.id.equals(d.id))).getSingleOrNull();
    final order = existing?.sortOrder ??
        ((await db.customSelect('SELECT coalesce(max(sort_order), -1) AS m FROM label_defs').getSingle())
                .read<int>('m') +
            1);
    await db.into(db.labelDefs).insertOnConflictUpdate(LabelRow(
          id: d.id,
          name: d.name,
          level: d.level.name,
          kind: d.kind.name,
          optionsJson: jsonEncode(d.options),
          required: d.required,
          sortOrder: order,
          updatedAt: _now(),
          deleted: false,
        ));
    _changed();
  }

  Future<void> reorderLabels(List<String> ids) async {
    await db.transaction(() async {
      for (var i = 0; i < ids.length; i++) {
        await (db.update(db.labelDefs)..where((l) => l.id.equals(ids[i])))
            .write(LabelDefsCompanion(sortOrder: Value(i), updatedAt: Value(_now())));
      }
    });
    _changed();
  }

  /// Units and teeth that hold a non-empty value for this label.
  Future<int> labelUsage(String labelId) async {
    var n = 0;
    for (final u in await units()) {
      if ((u.labels[labelId] ?? '').isNotEmpty) n++;
    }
    for (final t in await allTeeth()) {
      if ((t.labels[labelId] ?? '').isNotEmpty) n++;
    }
    return n;
  }

  /// Removes the label and every value it holds.
  Future<void> deleteLabel(String labelId) async {
    await removeLabelDef(labelId);
    await clearLabelValues(labelId);
  }

  /// Removes the label from the project's settings; its values stay until [clearLabelValues].
  Future<void> removeLabelDef(String labelId) async {
    await (db.update(db.labelDefs)..where((l) => l.id.equals(labelId)))
        .write(LabelDefsCompanion(deleted: const Value(true), updatedAt: Value(_now())));
    _changed();
  }

  /// Removes a label's values from every unit and tooth.
  Future<void> clearLabelValues(String labelId) async {
    await db.transaction(() async {
      for (final u in await units()) {
        if (u.labels.containsKey(labelId)) await saveUnit(u.copyWith(labels: {...u.labels}..remove(labelId)));
      }
      for (final t in await allTeeth()) {
        if (t.labels.containsKey(labelId)) await saveTooth(t.copyWith(labels: {...t.labels}..remove(labelId)));
      }
    });
    _changed();
  }

  // ------------------------------------------------------------------- units

  Unit _unit(UnitRow r) => Unit(
        id: r.id,
        kind: UnitKind.values.byName(r.kind),
        code: r.code,
        labels: (jsonDecode(r.labelsJson) as Map<String, dynamic>).cast<String, String>(),
        scores: _scores(r.scoresJson),
        absent: [
          for (final a in jsonDecode(r.absentJson) as List) AbsentTooth.fromJson(a as Map<String, dynamic>),
        ],
      );

  Future<List<Unit>> units() async {
    final rows = await (db.select(db.units)
          ..where((u) => u.deleted.equals(false))
          ..orderBy([(u) => OrderingTerm(expression: u.code)]))
        .get();
    return rows.map(_unit).toList();
  }

  Future<Unit?> unitById(String id) async {
    final r = await (db.select(db.units)..where((u) => u.id.equals(id) & u.deleted.equals(false))).getSingleOrNull();
    return r == null ? null : _unit(r);
  }

  Future<Unit?> unitByCode(String code) async {
    for (final u in await units()) {
      if (_norm(u.code) == _norm(code)) return u;
    }
    return null;
  }

  Future<void> _checkFree(String code, {String? except}) async {
    final other = await unitByCode(code);
    if (other != null && other.id != except) throw DuplicateUnitCode(code.trim());
  }

  Future<Unit> addUnit(UnitKind kind, String code, {Map<String, String> labels = const {}}) async {
    await _checkFree(code);
    final now = _now();
    final u = Unit(id: _uuid.v4(), kind: kind, code: code.trim(), labels: labels);
    await db.into(db.units).insert(UnitRow(
          id: u.id,
          kind: kind.name,
          code: u.code,
          labelsJson: jsonEncode(labels),
          scoresJson: '{}',
          absentJson: '[]',
          createdBy: observer,
          createdAt: now,
          updatedAt: now,
          deleted: false,
          version: 1,
          syncState: _newState,
          baseVersion: 0,
        ));
    _changed();
    return u;
  }

  /// Saves labels, scores, absent teeth, kind and code (code must stay unique).
  Future<void> saveUnit(Unit u) async {
    await _checkFree(u.code, except: u.id);
    await (db.update(db.units)..where((r) => r.id.equals(u.id))).write(UnitsCompanion(
      kind: Value(u.kind.name),
      code: Value(u.code.trim()),
      labelsJson: Value(jsonEncode(u.labels)),
      scoresJson: Value(jsonEncode(u.scores)),
      absentJson: Value(jsonEncode([for (final a in u.absent) a.toJson()])),
      updatedAt: Value(_now()),
    ));
    await _touch('units', 'id = ?', [u.id]);
    _changed();
  }

  /// Soft-deletes the unit and its teeth.
  Future<void> deleteUnit(String id) async {
    await db.transaction(() async {
      await _touch('teeth', 'unit_id = ? AND deleted = 0', [id]);
      await (db.update(db.units)..where((u) => u.id.equals(id)))
          .write(UnitsCompanion(deleted: const Value(true), updatedAt: Value(_now())));
      await (db.update(db.teeth)..where((t) => t.unitId.equals(id)))
          .write(TeethCompanion(deleted: const Value(true), updatedAt: Value(_now())));
      await _touch('units', 'id = ?', [id]);
    });
    _changed();
  }

  // ------------------------------------------------------------------- teeth

  Tooth _tooth(ToothRow r) => Tooth(
        id: r.id,
        unitId: r.unitId,
        dentition: Dentition.values.byName(r.dentition),
        jaw: Jaw.values.byName(r.jaw),
        side: Side.values.byName(r.side),
        type: ToothType.values.byName(r.type),
        inventoryNo: r.inventoryNo,
        labels: (jsonDecode(r.labelsJson) as Map<String, dynamic>).cast<String, String>(),
        scores: _scores(r.scoresJson),
        createdBy: r.createdBy,
      );

  Future<List<Tooth>> teethOf(String unitId) async {
    final rows = await (db.select(db.teeth)
          ..where((t) => t.unitId.equals(unitId) & t.deleted.equals(false))
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
        .get();
    return rows.map(_tooth).toList();
  }

  Future<List<Tooth>> allTeeth() async {
    final rows = await (db.select(db.teeth)
          ..where((t) => t.deleted.equals(false))
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
        .get();
    return rows.map(_tooth).toList();
  }

  /// Inserts [draft] with a new id; its own id is ignored.
  Future<Tooth> addTooth(Tooth draft) async {
    final now = _now();
    final id = _uuid.v4();
    await db.into(db.teeth).insert(ToothRow(
          id: id,
          unitId: draft.unitId,
          dentition: draft.dentition.name,
          jaw: draft.jaw.name,
          side: draft.side.name,
          type: draft.type.name,
          inventoryNo: draft.inventoryNo,
          labelsJson: jsonEncode(draft.labels),
          scoresJson: jsonEncode(draft.scores),
          createdBy: observer,
          createdAt: now,
          updatedAt: now,
          deleted: false,
          version: 1,
          syncState: _newState,
          baseVersion: 0,
        ));
    _changed();
    return (await (db.select(db.teeth)..where((t) => t.id.equals(id))).map(_tooth).getSingle());
  }

  Future<void> saveTooth(Tooth t) async {
    await (db.update(db.teeth)..where((r) => r.id.equals(t.id))).write(TeethCompanion(
      unitId: Value(t.unitId),
      dentition: Value(t.dentition.name),
      jaw: Value(t.jaw.name),
      side: Value(t.side.name),
      type: Value(t.type.name),
      inventoryNo: Value(t.inventoryNo),
      labelsJson: Value(jsonEncode(t.labels)),
      scoresJson: Value(jsonEncode(t.scores)),
      updatedAt: Value(_now()),
    ));
    await _touch('teeth', 'id = ?', [t.id]);
    _changed();
  }

  /// Brings a soft-deleted unit back (its own deleted teeth stay deleted).
  Future<void> undeleteUnit(String id) async {
    await (db.update(db.units)..where((u) => u.id.equals(id)))
        .write(UnitsCompanion(deleted: const Value(false), updatedAt: Value(_now())));
    await _touch('units', 'id = ?', [id]);
    _changed();
  }

  /// New ids for every unit and tooth (a restored copy must not share row ids with the original).
  Future<void> renewRowIds() async {
    await db.transaction(() async {
      for (final u in await db.select(db.units).get()) {
        final id = _uuid.v4();
        await db.customStatement('UPDATE units SET id = ? WHERE id = ?', [id, u.id]);
        await db.customStatement('UPDATE teeth SET unit_id = ? WHERE unit_id = ?', [id, u.id]);
      }
      for (final t in await db.select(db.teeth).get()) {
        await db.customStatement('UPDATE teeth SET id = ? WHERE id = ?', [_uuid.v4(), t.id]);
      }
    });
    _changed();
  }

  Future<void> deleteTooth(String id) async {
    await (db.update(db.teeth)..where((t) => t.id.equals(id)))
        .write(TeethCompanion(deleted: const Value(true), updatedAt: Value(_now())));
    await _touch('teeth', 'id = ?', [id]);
    _changed();
  }

  // -------------------------------------------------------------------- sync

  String? get cloudId => _meta.cloudId;
  String? get serverUrl => _meta.serverUrl;

  /// Linked to a team server: local writes are marked pending.
  bool get isTeam => cloudId != null;

  /// Version of the shared settings this copy holds (0 = never synced).
  int get defVersion => _meta.defVersion;

  String get _newState => isTeam ? 'pending' : 'synced';

  /// A local write: one more local revision, pending in a team project.
  Future<void> _touch(String table, String where, List<Object> args) => db.customStatement(
      "UPDATE $table SET version = version + 1${isTeam ? ", sync_state = 'pending'" : ''} WHERE $where", args);

  Future<void> linkToCloud(String cloudId, String serverUrl) =>
      _writeMeta(_meta.copyWith(cloudId: Value(cloudId), serverUrl: Value(serverUrl)));

  /// A stand-alone local project again: no link, nothing pending, no conflicts.
  Future<void> unlinkFromCloud() async {
    await db.transaction(() async {
      await db.customStatement("UPDATE units SET sync_state = 'synced', base_version = version");
      await db.customStatement("UPDATE teeth SET sync_state = 'synced', base_version = version");
      await db.delete(db.conflicts).go();
    });
    await _writeMeta(_meta.copyWith(
        cloudId: const Value(null), serverUrl: const Value(null), lastPull: const Value(null), defVersion: 0));
  }

  UnitRecord _unitRecord(UnitRow r) => UnitRecord(
      unit: _unit(r), createdBy: r.createdBy, createdAt: r.createdAt.toUtc(), modifiedAt: r.updatedAt.toUtc(),
      version: r.version, deleted: r.deleted);

  ToothRecord _toothRecord(ToothRow r) => ToothRecord(
      tooth: _tooth(r), createdBy: r.createdBy, createdAt: r.createdAt.toUtc(), modifiedAt: r.updatedAt.toUtc(),
      version: r.version, deleted: r.deleted);

  /// Units with local changes not yet on the server, deleted ones included.
  Future<List<UnitRecord>> pendingUnits() async =>
      (await (db.select(db.units)..where((u) => u.syncState.equals('pending'))).get()).map(_unitRecord).toList();

  Future<List<ToothRecord>> pendingTeeth() async =>
      (await (db.select(db.teeth)..where((t) => t.syncState.equals('pending'))).get()).map(_toothRecord).toList();

  /// Every unit and tooth, deleted ones included (an upload keeps deletions so no device revives them).
  Future<List<UnitRecord>> unitRecords() async => (await db.select(db.units).get()).map(_unitRecord).toList();
  Future<List<ToothRecord>> toothRecords() async => (await db.select(db.teeth).get()).map(_toothRecord).toList();

  /// Links the project after an upload. [units] and [teeth] hold the rows that are on the server. Anything
  /// recorded or changed since stays pending.
  Future<void> finishUpload(String cloudId, String serverUrl,
      {required Map<String, UploadedRow> units, required Map<String, UploadedRow> teeth}) async {
    await db.transaction(() async {
      for (final (table, uploaded) in [('units', units), ('teeth', teeth)]) {
        await db.customStatement("UPDATE $table SET sync_state = 'pending'");
        for (final e in uploaded.entries) {
          final (:base, :revision) = e.value;
          await db.customStatement('UPDATE $table SET base_version = ? WHERE id = ?', [base, e.key]);
          if (revision == null) continue;
          await db.customStatement("UPDATE $table SET sync_state = 'synced', version = ? WHERE id = ? AND version = ?",
              [base, e.key, revision]);
        }
      }
      await linkToCloud(cloudId, serverUrl);
    });
    _changed();
  }

  /// The unit as stored, deleted or not.
  Future<UnitRecord?> unitRecord(String id) async {
    final r = await (db.select(db.units)..where((u) => u.id.equals(id))).getSingleOrNull();
    return r == null ? null : _unitRecord(r);
  }

  Future<ToothRecord?> toothRecord(String id) async {
    final r = await (db.select(db.teeth)..where((t) => t.id.equals(id))).getSingleOrNull();
    return r == null ? null : _toothRecord(r);
  }

  String _table(String kind) => switch (kind) {
        'unit' => 'units',
        'tooth' => 'teeth',
        _ => throw ArgumentError.value(kind, 'kind'),
      };

  /// Server version a pending edit is based on (0 for rows never uploaded).
  Future<int> baseVersion(String kind, String id) async {
    final r = await db.customSelect('SELECT base_version FROM ${_table(kind)} WHERE id = ?',
        variables: [Variable(id)]).getSingleOrNull();
    return r?.read<int>('base_version') ?? 0;
  }

  /// The server took local revision [pushedVersion] as [serverVersion]. A row edited again meanwhile stays
  /// pending, now based on [serverVersion].
  Future<void> markSynced(String kind, String id, int serverVersion, {required int pushedVersion}) async {
    final t = _table(kind);
    await db.transaction(() async {
      final r = await db.customSelect('SELECT version FROM $t WHERE id = ?', variables: [Variable(id)])
          .getSingleOrNull();
      if (r == null) return;
      if (r.read<int>('version') == pushedVersion) {
        await db.customStatement(
            "UPDATE $t SET sync_state = 'synced', version = ?, base_version = ? WHERE id = ?",
            [serverVersion, serverVersion, id]);
      } else {
        await db.customStatement('UPDATE $t SET base_version = ? WHERE id = ?', [serverVersion, id]);
      }
    });
    _changed();
  }

  Future<bool> _pending(String table, String id) async {
    final r = await db.customSelect('SELECT sync_state FROM $table WHERE id = ?', variables: [Variable(id)])
        .getSingleOrNull();
    return r?.read<String>('sync_state') == 'pending';
  }

  /// Applies a server unit. Refuses (false) when this copy has a pending edit, unless [force]. A deletion
  /// of a unit that still has live pending teeth here becomes a 'deleted' conflict instead. Never checks
  /// the code: a pulled unit may share one with a unit not uploaded yet, until the server decides.
  Future<bool> applyRemoteUnit(UnitRecord r, {bool force = false}) =>
      // One transaction: a local edit can never land between the pending check and the write.
      db.transaction(() => _applyRemoteUnit(r, force));

  Future<bool> _applyRemoteUnit(UnitRecord r, bool force) async {
    final id = r.unit.id;
    if (!force && await _pending('units', id)) return false;
    if (!force && r.deleted) {
      final waiting = await db.customSelect(
          "SELECT count(*) AS n FROM teeth WHERE unit_id = ? AND deleted = 0 AND sync_state = 'pending'",
          variables: [Variable(id)]).getSingle();
      if (waiting.read<int>('n') > 0) {
        await addConflict('unit', id, 'deleted', r.toJson());
        return true;
      }
    }
    final u = r.unit;
    await db.into(db.units).insertOnConflictUpdate(UnitRow(
          id: id,
          kind: u.kind.name,
          code: u.code,
          labelsJson: jsonEncode(u.labels),
          scoresJson: jsonEncode(u.scores),
          absentJson: jsonEncode([for (final a in u.absent) a.toJson()]),
          createdBy: r.createdBy,
          createdAt: r.createdAt,
          updatedAt: r.modifiedAt,
          deleted: r.deleted,
          version: r.version,
          syncState: 'synced',
          baseVersion: r.version,
        ));
    _changed();
    return true;
  }

  /// Applies a server tooth. Refuses (false) when this copy has a pending edit, unless [force].
  Future<bool> applyRemoteTooth(ToothRecord r, {bool force = false}) =>
      db.transaction(() => _applyRemoteTooth(r, force));

  Future<bool> _applyRemoteTooth(ToothRecord r, bool force) async {
    final t = r.tooth;
    if (!force && await _pending('teeth', t.id)) return false;
    await db.into(db.teeth).insertOnConflictUpdate(ToothRow(
          id: t.id,
          unitId: t.unitId,
          dentition: t.dentition.name,
          jaw: t.jaw.name,
          side: t.side.name,
          type: t.type.name,
          inventoryNo: t.inventoryNo,
          labelsJson: jsonEncode(t.labels),
          scoresJson: jsonEncode(t.scores),
          createdBy: r.createdBy,
          createdAt: r.createdAt,
          updatedAt: r.modifiedAt,
          deleted: r.deleted,
          version: r.version,
          syncState: 'synced',
          baseVersion: r.version,
        ));
    _changed();
    return true;
  }

  /// Takes the server's settings: name, labels in its order (others dropped), active traits.
  Future<void> replaceDefinition(ProjectDef d) async {
    await db.transaction(() async {
      final keep = {for (final l in d.labels) l.id};
      await (db.update(db.labelDefs)..where((l) => l.id.isNotIn(keep)))
          .write(LabelDefsCompanion(deleted: const Value(true), updatedAt: Value(_now())));
      for (var i = 0; i < d.labels.length; i++) {
        final l = d.labels[i];
        await db.into(db.labelDefs).insertOnConflictUpdate(LabelRow(
              id: l.id,
              name: l.name,
              level: l.level.name,
              kind: l.kind.name,
              optionsJson: jsonEncode(l.options),
              required: l.required,
              sortOrder: i,
              updatedAt: _now(),
              deleted: false,
            ));
      }
    });
    await _writeMeta(_meta.copyWith(
        name: d.name, activeTraitsJson: jsonEncode(d.activeTraits.toList()..sort()), defVersion: d.version));
  }

  Future<void> setDefVersion(int v) => _writeMeta(_meta.copyWith(defVersion: v));

  /// This project's settings as the server stores them.
  Future<ProjectDef> definition() async => ProjectDef(
      id: cloudId ?? projectId, name: projectName, labels: await labels(), activeTraits: activeTraits,
      version: defVersion);

  Future<List<SyncConflict>> conflicts() async => [
        for (final c in await db.select(db.conflicts).get())
          SyncConflict(c.kind, c.rowId, c.reason, (jsonDecode(c.serverJson) as Map).cast<String, Object?>()),
      ];

  Future<void> addConflict(String kind, String rowId, String reason, Map<String, Object?> server) async {
    await db.into(db.conflicts).insertOnConflictUpdate(
        ConflictRow(kind: kind, rowId: rowId, reason: reason, serverJson: jsonEncode(server)));
    _changed();
  }

  Future<void> removeConflict(String kind, String rowId) async {
    await (db.delete(db.conflicts)..where((c) => c.kind.equals(kind) & c.rowId.equals(rowId))).go();
    _changed();
  }

  /// Hard delete of a row the server never saw.
  Future<void> discardUnit(String id) async {
    await (db.delete(db.units)..where((u) => u.id.equals(id))).go();
    _changed();
  }

  Future<void> discardTooth(String id) async {
    await (db.delete(db.teeth)..where((t) => t.id.equals(id))).go();
    _changed();
  }

  Future<DateTime?> lastPull() async => _meta.lastPull == null ? null : DateTime.parse(_meta.lastPull!).toUtc();

  Future<void> setLastPull(DateTime t) =>
      _writeMeta(_meta.copyWith(lastPull: Value(t.toUtc().toIso8601String())));
}
