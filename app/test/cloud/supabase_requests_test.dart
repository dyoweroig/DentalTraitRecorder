import 'dart:convert';

import 'package:dental_trait_recorder/cloud/cloud_api.dart';
import 'package:dental_trait_recorder/cloud/supabase_cloud_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The requests the adapter really sends, answered by a small stand-in for the server's tables.
void main() {
  SupabaseCloudApi api(Future<http.Response> Function(http.Request) answer) => SupabaseCloudApi(SupabaseClient(
      'https://abc.supabase.co', 'key',
      httpClient: MockClient(answer), authOptions: const AuthClientOptions(autoRefreshToken: false)));

  http.Response json(http.Request r, Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status, request: r, headers: {'content-type': 'application/json'});

  test('a pull reads every row once, oldest first, when the server caps the page size', () async {
    final rows = [
      for (var i = 0; i < 25; i++)
        {
          'id': 'u${'$i'.padLeft(2, '0')}',
          'kind': 'individual',
          'code': 'UE-$i',
          'version': 1,
          'created_at': '2026-01-01T00:00:00+00:00',
          'modified_at': '2026-01-01T00:00:00+00:00',
          // Runs of rows share a time, as rows uploaded in one go do.
          'updated_at': '2026-01-01T00:00:0${i ~/ 7}+00:00',
        },
    ];
    var requests = 0;
    final pull = await api((r) async {
      if (!r.url.path.endsWith('/units')) return json(r, []);
      if (++requests > 20) fail('the pull does not advance');
      final q = r.url.queryParameters;
      int order(Map a, Map b) => '${a['updated_at']}${a['id']}'.compareTo('${b['updated_at']}${b['id']}');
      final asc = q['order']!.startsWith('updated_at.asc') && q['order']!.contains('id.asc');
      final sorted = [...rows]..sort((a, b) => asc ? order(a, b) : order(b, a));
      final after = RegExp(r'updated_at\.gt\."([^"]+)".*id\.gt\.(\w+)').firstMatch(q['or'] ?? '');
      final left = after == null
          ? sorted
          : sorted.where((x) => '${x['updated_at']}${x['id']}'.compareTo('${after[1]}${after[2]}') > 0);
      return json(r, left.take(10).toList());
    }).changesSince('p1', null);
    expect(pull.units.map((u) => u.unit.id), rows.map((r) => r['id']));
  });

  test('a project the user was removed from says so in plain words', () async {
    final answer = api((r) async => json(r, {
          'code': 'PGRST116',
          'message': 'JSON object requested, multiple (or no) rows returned',
          'details': 'The result contains 0 rows',
          'hint': null,
        }, 406)).fetchDefinition('p1');
    await expectLater(
        answer,
        throwsA(isA<CloudDenied>().having((e) => e.message, 'message',
            'You no longer have access to this project. Ask one of its owners to add you again.')));
  });
}
