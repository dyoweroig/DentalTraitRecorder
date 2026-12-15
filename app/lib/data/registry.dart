import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class RecentProject {
  const RecentProject(this.path, this.name, this.openedAt);

  final String path;
  final String name;
  final DateTime openedAt;
}

/// Recently opened project files, most recent first.
class Registry {
  static const _key = 'recent_projects';
  static const _max = 15;

  Future<List<RecentProject>> recents() async {
    final raw = (await SharedPreferences.getInstance()).getStringList(_key) ?? const [];
    return [
      for (final s in raw)
        () {
          final m = jsonDecode(s) as Map<String, Object?>;
          return RecentProject(m['path'] as String, m['name'] as String, DateTime.parse(m['openedAt'] as String));
        }()
    ];
  }

  Future<void> remember(String path, String name) async {
    final list = (await recents()).where((d) => d.path != path).toList()
      ..insert(0, RecentProject(path, name, DateTime.now()));
    await _save(list.take(_max).toList());
  }

  Future<void> forget(String path) async => _save((await recents()).where((d) => d.path != path).toList());

  Future<void> _save(List<RecentProject> list) async {
    await (await SharedPreferences.getInstance()).setStringList(_key, [
      for (final d in list) jsonEncode({'path': d.path, 'name': d.name, 'openedAt': d.openedAt.toIso8601String()})
    ]);
  }

  // ------------------------------------------------------------ team projects

  static const _copies = 'team_copies';
  static const _roles = 'team_roles';

  Future<Map<String, dynamic>> _map(String key) async =>
      jsonDecode((await SharedPreferences.getInstance()).getString(key) ?? '{}') as Map<String, dynamic>;

  Future<void> _putMap(String key, Map<String, dynamic> m) async =>
      (await SharedPreferences.getInstance()).setString(key, jsonEncode(m));

  /// This device's copy of a team project, or null.
  Future<String?> copyFor(String projectId) async => ((await _map(_copies))[projectId] as Map?)?['path'] as String?;

  /// The server a team project's copy came from.
  Future<String?> serverFor(String projectId) async =>
      ((await _map(_copies))[projectId] as Map?)?['server'] as String?;

  Future<void> rememberCopy(String projectId, String path, String serverUrl) async =>
      _putMap(_copies, (await _map(_copies))..[projectId] = {'path': path, 'server': serverUrl});

  /// The last role seen for a team project (for offline use).
  Future<String?> roleFor(String projectId) async => (await _map(_roles))[projectId] as String?;

  Future<void> rememberRole(String projectId, String role) async =>
      _putMap(_roles, (await _map(_roles))..[projectId] = role);
}
