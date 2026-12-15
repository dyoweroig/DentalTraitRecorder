import 'dart:io';

import 'package:dental_trait_recorder/cloud/cloud_connection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final setup = File('assets/supabase_setup.sql').readAsStringSync();

  test('setup SQL is every migration in order', () {
    final migrations = Directory('../supabase/migrations')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.sql'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    expect(migrations, isNotEmpty);
    final body = migrations.map((f) => f.readAsStringSync().replaceAll('\r\n', '\n')).join('\n');
    expect(setup.replaceAll('\r\n', '\n'), endsWith(body));
  });

  test('setup SQL defines every function the app calls', () {
    for (final name in ['my_role', 'create_project', 'update_project', 'push_unit', 'push_tooth', 'app_schema_version']) {
      expect(setup, contains('create or replace function public.$name('), reason: name);
    }
  });

  test('schema version matches the app', () {
    expect(kSchemaVersion, 1);
    expect(RegExp(r'app_schema_version\(\) returns int\s+language sql immutable as \$\$ select 1 \$\$').hasMatch(setup), isTrue);
  });

  test('internal helpers cannot be called by signed-in users', () {
    expect(
        setup,
        contains('revoke execute on function public._require(uuid, text[]), '
            'public._unit_with_code(uuid, text, uuid) from public, anon, authenticated;'));
  });

  test('a unit deletion with live teeth on the server answers has_teeth', () {
    expect(setup, contains("'status', 'has_teeth'"));
  });

  test('an upload never takes over rows of another project', () {
    expect(setup, contains('A unit or tooth in this upload belongs to another project'));
  });

  test('setup SQL never mentions the secret key', () {
    expect(setup.contains('service_role'), isFalse);
  });
}
