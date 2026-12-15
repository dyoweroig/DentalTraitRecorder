import 'dart:io';

import 'package:collection/collection.dart';

import '../data/files.dart';
import '../data/local_store.dart';
import '../data/model.dart';
import 'cloud_api.dart';
import 'sync_engine.dart';

/// A new team project: on the server (the caller is its owner, [members] are invited) and in a linked
/// local copy at [file]. Needs a connection.
Future<LocalStore> createTeamProject({
  required CloudApi api,
  required File file,
  required String name,
  required String observer,
  required List<LabelDef> labels,
  required String serverUrl,
  List<Member> members = const [],
}) async {
  final store = await LocalStore.create(file, name: name, observer: observer, labels: labels);
  try {
    await api.createProject(await store.definition());
    for (final m in members) {
      await api.setMember(store.projectId, m.email.trim().toLowerCase(), m.role);
    }
    await store.linkToCloud(store.projectId, serverUrl);
    await store.setDefVersion(1);
    return store;
  } catch (_) {
    await store.close();
    if (file.existsSync()) file.deleteSync();
    rethrow;
  }
}

/// First open of a team project on this device: a linked copy in [folder], filled from the server.
Future<LocalStore> openTeamCopy({
  required CloudApi api,
  required String projectId,
  required Directory folder,
  required String observer,
  required String serverUrl,
}) async {
  final def = await api.fetchDefinition(projectId);
  await folder.create(recursive: true);
  final store =
      await LocalStore.create(freeDatabaseFile(folder.path, def.name), name: def.name, observer: observer, labels: def.labels);
  await store.linkToCloud(projectId, serverUrl);
  final engine = SyncEngine(store, api);
  try {
    await engine.syncNow();
  } finally {
    await engine.dispose();
  }
  return store;
}

/// Uploads a local project (settings, every unit and tooth, deleted ones too) in chunks, then links it.
/// An interrupted upload simply runs again: the server keeps the rows it already has, and those changed here
/// since the earlier try stay pending for the sync engine, which sends them as edits.
Future<void> moveToTeam(LocalStore store, CloudApi api, String serverUrl, {int chunk = 500}) async {
  final id = store.projectId;
  final def = await store.definition();
  await api.createProject(def);
  final before = await api.changesSince(id, null); // what an earlier try left there
  final there = <String, Map<String, Object?>>{
    for (final u in before.units) u.unit.id: u.toJson(),
    for (final t in before.teeth) t.tooth.id: t.toJson(),
  };
  final codes = {
    for (final u in before.units)
      if (!u.deleted) _code(u.unit.code): u.unit.id,
  };

  final units = await store.unitRecords();
  final teeth = await store.toothRecords();
  // An ID that another individual still has on the server: the engine sends this unit, after that one's change.
  final waiting = {
    for (final u in units)
      if (!u.deleted && (codes[_code(u.unit.code)] ?? u.unit.id) != u.unit.id) u.unit.id,
  };
  final newUnits = [for (final u in units) if (!there.containsKey(u.unit.id) && !waiting.contains(u.unit.id)) u];
  final newTeeth = [for (final t in teeth) if (!there.containsKey(t.tooth.id) && !waiting.contains(t.tooth.unitId)) t];
  for (final part in newUnits.slices(chunk)) {
    await api.createProject(def, units: part);
  }
  for (final part in newTeeth.slices(chunk)) {
    await api.createProject(def, teeth: part);
  }

  // Settings changed while the rows went up, or since an earlier try.
  final server = await api.fetchDefinition(id);
  final now = await store.definition();
  var defVersion = server.version;
  if (!_same(now.toJson(), server.toJson())) {
    switch (await api.updateDefinition(now, baseVersion: server.version)) {
      case PushOk(:final version):
        defVersion = version;
      default:
        throw const CloudDenied(settingsClash);
    }
  }

  UploadedRow uploaded(String id, int revision, Map<String, Object?> mine) {
    final theirs = there[id];
    if (theirs == null) return (base: 1, revision: revision);
    if (_same(mine, theirs)) return (base: (theirs['version']! as num).toInt(), revision: revision);
    return (base: 1, revision: null);
  }

  await store.finishUpload(id, serverUrl, units: {
    for (final u in units)
      if (!waiting.contains(u.unit.id)) u.unit.id: uploaded(u.unit.id, u.version, u.toJson()),
  }, teeth: {
    for (final t in teeth)
      if (there.containsKey(t.tooth.id) || !waiting.contains(t.tooth.unitId))
        t.tooth.id: uploaded(t.tooth.id, t.version, t.toJson()),
  });
  await store.setDefVersion(defVersion);
}

String _code(String code) => code.trim().toLowerCase();

/// Same content, whatever the versions and times.
bool _same(Map<String, Object?> a, Map<String, Object?> b) {
  Map<String, Object?> content(Map<String, Object?> j) =>
      {...j}..removeWhere((k, _) => const {'version', 'created_by', 'created_at', 'modified_at'}.contains(k));
  return const DeepCollectionEquality().equals(content(a), content(b));
}
