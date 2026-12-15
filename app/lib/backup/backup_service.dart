import 'dart:io';

import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../app_info.dart';
import '../catalog/catalog.dart';
import '../data/files.dart';
import '../data/local_store.dart';
import '../export/excel_export.dart';

/// A backup that had to run before a change failed, so the change was not made.
class BackupFailed implements Exception {
  BackupFailed(this.cause);

  final Object cause;

  /// Runs [backup]; any failure comes out as [BackupFailed].
  static Future<void> guard(Future<void> Function() backup) async {
    try {
      await backup();
    } catch (e) {
      throw BackupFailed(e);
    }
  }

  @override
  String toString() => '$cause';
}

class BackupInfo {
  const BackupInfo(this.projectId, this.projectName, this.at, this.sqlite, this.xlsx);

  final String projectId;
  final String projectName;
  final DateTime at;
  final File sqlite;
  final File xlsx;
}

/// One folder per project, `<backups>/<name>/`, holding `<name> <yyyy-MM-dd HH-mm>.sqlite|.xlsx`.
/// A hidden `.project-id` file ties the folder to its project, so two projects with the same name get
/// `<name>` and `<name> (2)`.
class BackupService {
  BackupService(this.dir, {required this.catalog, this.keep = 20, DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final Directory dir;
  final Catalog catalog;
  final int keep;
  final DateTime Function() _now;

  static const _idFile = '.project-id';
  static final _stamp = DateFormat('yyyy-MM-dd HH-mm');
  static final _namePattern = RegExp(r'^(.*) (\d{4})-(\d{2})-(\d{2}) (\d{2})-(\d{2})\.sqlite$');

  /// Last backed-up state per project id, for [backup]'s `onlyIfChanged`.
  final Map<String, String> _lastStamp = {};

  String _join(String a, String b) => '$a${Platform.pathSeparator}$b';

  Directory? _findFolder(String projectId) {
    if (!dir.existsSync()) return null;
    for (final d in dir.listSync().whereType<Directory>()) {
      final f = File(_join(d.path, _idFile));
      if (f.existsSync() && f.readAsStringSync().trim() == projectId) return d;
    }
    return null;
  }

  Directory _folderFor(String projectId, String name) {
    final existing = _findFolder(projectId);
    if (existing != null) return existing;
    final base = sanitizeFileName(name);
    for (var i = 1;; i++) {
      final d = Directory(_join(dir.path, i == 1 ? base : '$base ($i)'));
      if (d.existsSync()) continue;
      d.createSync(recursive: true);
      File(_join(d.path, _idFile)).writeAsStringSync(projectId);
      return d;
    }
  }

  /// Copies the project and its Excel export. With [onlyIfChanged], returns null and writes nothing when the
  /// project is unchanged since this service last backed it up, so idle time does not push older backups out.
  Future<BackupInfo?> backup(LocalStore store, {bool onlyIfChanged = false}) {
    final run = _queue.then((_) => _backup(store, onlyIfChanged));
    _queue = run.then((_) {}, onError: (_) {});
    return run;
  }

  /// Backups run one at a time, so two in the same minute never write the same file together.
  Future<void> _queue = Future.value();

  /// Completes when every backup started so far has finished.
  Future<void> get idle => _queue;

  Future<BackupInfo?> _backup(LocalStore store, bool onlyIfChanged) async {
    final id = store.projectId;
    final stamp = await store.changeStamp();
    if (onlyIfChanged && _lastStamp[id] == stamp) return null;
    final folder = _folderFor(id, store.projectName);
    final at = _now();
    final base = _join(folder.path, '${sanitizeFileName(store.projectName)} ${_stamp.format(at)}');
    final sqlite = File('$base.sqlite');
    final xlsx = File('$base.xlsx');
    if (sqlite.existsSync()) await sqlite.delete(); // same minute: replace
    await store.vacuumInto(sqlite);
    await xlsx.writeAsBytes(await buildWorkbook(store, catalog, appVersion: appVersion, now: at), flush: true);
    await _prune(id);
    _lastStamp[id] = stamp;
    return BackupInfo(id, store.projectName, at, sqlite, xlsx);
  }

  /// The newest backup of a project, or null.
  Future<BackupInfo?> latest(String projectId) async => (await list(projectId)).firstOrNull;

  /// Backups of one project, newest first.
  Future<List<BackupInfo>> list(String projectId) async {
    final folder = _findFolder(projectId);
    if (folder == null) return [];
    final result = <BackupInfo>[];
    for (final f in folder.listSync().whereType<File>()) {
      final m = _namePattern.firstMatch(f.uri.pathSegments.last);
      if (m == null) continue;
      final n = [for (var i = 2; i <= 6; i++) int.parse(m.group(i)!)];
      result.add(BackupInfo(projectId, m.group(1)!, DateTime(n[0], n[1], n[2], n[3], n[4]), f,
          File('${f.path.substring(0, f.path.length - '.sqlite'.length)}.xlsx')));
    }
    result.sort((a, b) => b.at.compareTo(a.at));
    return result;
  }

  Future<void> _prune(String projectId) async {
    for (final old in (await list(projectId)).skip(keep)) {
      if (old.sqlite.existsSync()) await old.sqlite.delete();
      if (old.xlsx.existsSync()) await old.xlsx.delete();
    }
  }

  /// Copies a backup into [projectsDir] as a new project with its own id, never overwriting a file, and
  /// returns it.
  Future<File> restore(BackupInfo b, Directory projectsDir) async {
    await projectsDir.create(recursive: true);
    final target = freeFile(projectsDir.path, '${b.projectName} (restored ${_stamp.format(_now())})', 'sqlite');
    final copy = await b.sqlite.copy(target.path);
    final store = await LocalStore.open(copy);
    try {
      await store.setProjectId(const Uuid().v4());
      await store.unlinkFromCloud();
      await store.renewRowIds();
    } finally {
      await store.close();
    }
    return copy;
  }
}
