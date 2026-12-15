import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'cloud_api.dart';
import 'records.dart';

/// Network trouble → [CloudOffline]; anything the server refused → [CloudDenied]; the rest unchanged.
Object mapCloudError(Object e) {
  if (e is SocketException || e is http.ClientException || e is TimeoutException || e is HandshakeException) {
    return CloudOffline(e);
  }
  if (e is PostgrestException) {
    if (e.code == 'PGRST301' || e.message.contains('JWT expired')) {
      return const CloudDenied('Your session expired. Sign in again.');
    }
    if (e.code == 'PGRST116') {
      return const CloudDenied('You no longer have access to this project. Ask one of its owners to add you again.');
    }
    return CloudDenied(e.message);
  }
  if (e is AuthRetryableFetchException) return CloudOffline(e);
  if (e is AuthException) return CloudDenied(e.message);
  return e;
}

class SupabaseCloudApi implements CloudApi {
  SupabaseCloudApi(this.client, {this.timeout = const Duration(seconds: 15)});

  final SupabaseClient client;
  final Duration timeout;

  static const _page = 1000;

  Future<T> _call<T>(Future<T> Function() f) async {
    try {
      return await f().timeout(timeout);
    } catch (e) {
      final mapped = mapCloudError(e);
      if (identical(mapped, e)) rethrow;
      throw mapped;
    }
  }

  static Map<String, Object?> _map(Object? row) => Map<String, Object?>.from(row as Map);

  /// A unit as push_unit / create_project read it.
  static Map<String, Object?> unitToRpc(UnitRecord u) => u.toJson();
  static UnitRecord unitFromRow(Map<String, Object?> row) => UnitRecord.fromJson(row);
  static Map<String, Object?> toothToRpc(ToothRecord t) => t.toJson();
  static ToothRecord toothFromRow(Map<String, Object?> row) => ToothRecord.fromJson(row);
  static Map<String, Object?> defToRpc(ProjectDef d) => d.toJson();
  static ProjectDef defFromRow(Map<String, Object?> row) => ProjectDef.fromJson(row);

  /// A push_* answer as a [PushResult].
  static PushResult resultFromRpc(Object? answer) {
    final a = _map(answer);
    return switch (a['status']) {
      'ok' => PushOk((a['version'] as num).toInt()),
      'conflict' => PushConflict(_map(a['row'])),
      'code_taken' => CodeTaken(unitFromRow(_map(a['row']))),
      'unit_missing' => UnitMissing(),
      'has_teeth' => HasTeeth(_map(a['row'])),
      final s => throw CloudDenied('Unexpected answer from the server: $s'),
    };
  }

  @override
  Future<List<CloudProject>> listProjects() => _call(() async {
        final uid = client.auth.currentUser?.id;
        final email = client.auth.currentUser?.email?.toLowerCase();
        if (uid == null) return <CloudProject>[];
        final rows = await client
            .from('members')
            .select('project_id, role, projects(name)')
            .or('user_id.eq.$uid,email.eq.$email');
        const rank = {'owner': 0, 'editor': 1, 'viewer': 2};
        final byId = <String, CloudProject>{};
        for (final r in rows) {
          final id = r['project_id'] as String;
          final role = r['role'] as String;
          final name = (r['projects'] as Map?)?['name'] as String? ?? '';
          if (byId[id] == null || rank[role]! < rank[byId[id]!.role]!) byId[id] = CloudProject(id, name, role);
        }
        return byId.values.toList()..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      });

  @override
  Future<ProjectDef> fetchDefinition(String projectId) =>
      _call(() async => defFromRow(await client.from('projects').select().eq('id', projectId).single()));

  @override
  Future<void> createProject(ProjectDef def,
          {List<UnitRecord> units = const [], List<ToothRecord> teeth = const []}) =>
      _call(() => client.rpc('create_project', params: {
            'def': defToRpc(def),
            'units': [for (final u in units) unitToRpc(u)],
            'teeth': [for (final t in teeth) toothToRpc(t)],
          }));

  @override
  Future<PushResult> updateDefinition(ProjectDef def, {required int baseVersion}) => _call(() async =>
      resultFromRpc(await client.rpc('update_project',
          params: {'p': def.id, 'def': defToRpc(def), 'base_version': baseVersion})));

  @override
  Future<PushResult> pushUnit(String projectId, UnitRecord u, {required int baseVersion}) => _call(() async =>
      resultFromRpc(await client.rpc('push_unit',
          params: {'p': projectId, 'u': unitToRpc(u), 'base_version': baseVersion})));

  @override
  Future<PushResult> pushTooth(String projectId, ToothRecord t, {required int baseVersion}) => _call(() async =>
      resultFromRpc(await client.rpc('push_tooth',
          params: {'p': projectId, 't': toothToRpc(t), 'base_version': baseVersion})));

  /// PostgREST filter for rows after ([updatedAt], [id]) in (updated_at, id) order.
  static String afterRow(String updatedAt, String id) =>
      'updated_at.gt."$updatedAt",and(updated_at.eq."$updatedAt",id.gt.$id)';

  /// Pages by key, not by offset: a row updated while the pages are read moves to the end and is read
  /// there, and no row is skipped. Stops on an empty page (the server may cap page sizes below [_page]).
  Future<List<Map<String, Object?>>> _since(String table, String projectId, DateTime? since) async {
    final out = <Map<String, Object?>>[];
    Map<String, Object?>? last;
    while (true) {
      var q = client.from(table).select().eq('project_id', projectId);
      if (last != null) {
        q = q.or(afterRow(last['updated_at'] as String, last['id'] as String));
      } else if (since != null) {
        q = q.gt('updated_at', since.toUtc().toIso8601String());
      }
      // order() sorts descending unless told otherwise.
      final rows = await q.order('updated_at', ascending: true).order('id', ascending: true).limit(_page);
      if (rows.isEmpty) return out;
      out.addAll(rows.map(_map));
      last = out.last;
    }
  }

  @override
  Future<Changes> changesSince(String projectId, DateTime? since) => _call(() async {
        final units = await _since('units', projectId, since);
        final teeth = await _since('teeth', projectId, since);
        DateTime? latest;
        for (final r in [...units, ...teeth]) {
          final t = DateTime.parse(r['updated_at'] as String).toUtc();
          if (latest == null || t.isAfter(latest)) latest = t;
        }
        return (units: units.map(unitFromRow).toList(), teeth: teeth.map(toothFromRow).toList(), latest: latest);
      });

  @override
  Stream<void> remoteChanges(String projectId) {
    late final RealtimeChannel channel;
    final controller = StreamController<void>.broadcast(onCancel: () => client.removeChannel(channel));
    void ping(PostgresChangePayload _) => controller.add(null);
    final byProject = PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'project_id', value: projectId);
    channel = client
        .channel('dtr-$projectId')
        .onPostgresChanges(
            event: PostgresChangeEvent.all, schema: 'public', table: 'units', filter: byProject, callback: ping)
        .onPostgresChanges(
            event: PostgresChangeEvent.all, schema: 'public', table: 'teeth', filter: byProject, callback: ping)
        .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'projects',
            filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'id', value: projectId),
            callback: ping)
        .subscribe();
    return controller.stream;
  }

  @override
  Future<String?> myRole(String projectId) =>
      _call(() async => await client.rpc('my_role', params: {'p': projectId}) as String?);

  @override
  Future<List<Member>> members(String projectId) => _call(() async {
        final rows = await client.from('members').select('email, role').eq('project_id', projectId).order('email', ascending: true);
        return [for (final r in rows) (email: r['email'] as String, role: r['role'] as String)];
      });

  @override
  Future<void> setMember(String projectId, String email, String role) => _call(() => client
      .from('members')
      .upsert({'project_id': projectId, 'email': email.trim().toLowerCase(), 'role': role},
          onConflict: 'project_id,email'));

  @override
  Future<void> removeMember(String projectId, String email) => _call(() =>
      client.from('members').delete().eq('project_id', projectId).eq('email', email.trim().toLowerCase()));
}
