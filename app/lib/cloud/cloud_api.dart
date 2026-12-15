import 'records.dart';

/// A team project the signed-in user can open.
class CloudProject {
  const CloudProject(this.id, this.name, this.role);

  final String id;
  final String name;

  /// 'owner' | 'editor' | 'viewer'
  final String role;
}

sealed class PushResult {}

class PushOk extends PushResult {
  PushOk(this.version);
  final int version;
}

/// Someone else changed the row since this device last saw it. [server] is the server row as json.
class PushConflict extends PushResult {
  PushConflict(this.server);
  final Map<String, Object?> server;
}

/// Another live unit on the server already uses this code.
class CodeTaken extends PushResult {
  CodeTaken(this.existing);
  final UnitRecord existing;
}

/// A unit deletion refused: the server still has live teeth in it (added on another device).
class HasTeeth extends PushResult {
  HasTeeth(this.server);
  final Map<String, Object?> server;
}

/// The tooth's unit is not on the server yet.
class UnitMissing extends PushResult {}

/// The cloud could not be reached (no internet, timeout, server down).
class CloudOffline implements Exception {
  const CloudOffline([this.cause]);
  final Object? cause;

  @override
  String toString() => 'Cloud unreachable${cause == null ? '' : ': $cause'}';
}

/// The server refused the action (not signed in, or the role doesn't allow it).
class CloudDenied implements Exception {
  const CloudDenied(this.message);
  final String message;

  @override
  String toString() => message;
}

typedef Member = ({String email, String role});

typedef Changes = ({List<UnitRecord> units, List<ToothRecord> teeth, DateTime? latest});

/// Everything the app asks of the team server. Network failures throw [CloudOffline]; refusals throw
/// [CloudDenied].
abstract class CloudApi {
  Future<List<CloudProject>> listProjects();
  Future<ProjectDef> fetchDefinition(String projectId);

  /// New team project, or one chunk of an upload. Safe to repeat.
  Future<void> createProject(ProjectDef def,
      {List<UnitRecord> units = const [], List<ToothRecord> teeth = const []});

  /// Owner only. [PushOk] or [PushConflict].
  Future<PushResult> updateDefinition(ProjectDef def, {required int baseVersion});

  /// [PushOk], [PushConflict] or [CodeTaken].
  Future<PushResult> pushUnit(String projectId, UnitRecord u, {required int baseVersion});

  /// [PushOk], [PushConflict] or [UnitMissing].
  Future<PushResult> pushTooth(String projectId, ToothRecord t, {required int baseVersion});

  /// Rows changed after [since] (all when null), and the latest server change time among them.
  Future<Changes> changesSince(String projectId, DateTime? since);

  /// Fires when someone else changes the project.
  Stream<void> remoteChanges(String projectId);

  Future<String?> myRole(String projectId);
  Future<List<Member>> members(String projectId);
  Future<void> setMember(String projectId, String email, String role);
  Future<void> removeMember(String projectId, String email);
}
