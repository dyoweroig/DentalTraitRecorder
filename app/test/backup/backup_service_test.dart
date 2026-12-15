import 'dart:io';

import 'package:dental_trait_recorder/backup/backup_service.dart';
import 'package:dental_trait_recorder/catalog/catalog.dart';
import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = Catalog.fromJson(File('assets/traits/traits.json').readAsStringSync());
  late Directory tmp;
  late LocalStore store;
  var clock = DateTime(2026, 12, 11, 9);

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('dtr_backup');
    await Directory('${tmp.path}/projects').create();
    store = await LocalStore.create(File('${tmp.path}/projects/site.sqlite'),
        name: 'Site/A', observer: 'AE', labels: const []);
    await store.addUnit(UnitKind.individual, 'UE-1');
  });

  tearDown(() async {
    await store.close();
    await tmp.delete(recursive: true);
  });

  BackupService service() => BackupService(Directory('${tmp.path}/backups'), catalog: catalog, now: () => clock);

  test('BackupFailed.guard reports any failure as BackupFailed', () async {
    await expectLater(BackupFailed.guard(() async => throw StateError('sqlite said no')),
        throwsA(isA<BackupFailed>().having((e) => '$e', 'message', contains('sqlite said no'))));
  });

  test('backup writes sqlite and xlsx with sanitised names', () async {
    final b = (await service().backup(store))!;
    expect(b.sqlite.existsSync(), isTrue);
    expect(b.xlsx.existsSync(), isTrue);
    expect(b.sqlite.uri.pathSegments.last, 'Site-A 2026-12-11 09-00.sqlite');
    expect(b.xlsx.uri.pathSegments.last, 'Site-A 2026-12-11 09-00.xlsx');
    expect(b.sqlite.parent.uri.pathSegments.where((s) => s.isNotEmpty).last, 'Site-A');
  });

  test('keeps only the 20 most recent, newest first', () async {
    final s = service();
    for (var i = 0; i < 22; i++) {
      clock = DateTime(2026, 12, 11, 9, i);
      await s.backup(store);
    }
    final list = await s.list(store.projectId);
    expect(list.length, 20);
    expect(list.first.at, DateTime(2026, 12, 11, 9, 21));
    expect(list.last.at, DateTime(2026, 12, 11, 9, 2));
  });

  test('onlyIfChanged skips an unchanged project', () async {
    final s = service();
    clock = DateTime(2026, 12, 11, 9);
    expect(await s.backup(store, onlyIfChanged: true), isNotNull);
    clock = DateTime(2026, 12, 11, 9, 15);
    expect(await s.backup(store, onlyIfChanged: true), isNull);
    await store.addUnit(UnitKind.individual, 'UE-2');
    clock = DateTime(2026, 12, 11, 9, 30);
    expect(await s.backup(store, onlyIfChanged: true), isNotNull);
    await store.rename('Site B');
    clock = DateTime(2026, 12, 11, 9, 45);
    expect(await s.backup(store, onlyIfChanged: true), isNotNull);
  });

  test('restore opens with the same units and its own project id', () async {
    final s = service();
    final b = (await s.backup(store))!;
    clock = DateTime(2026, 12, 11, 11, 30);
    final f = await s.restore(b, Directory('${tmp.path}/projects'));
    expect(f.uri.pathSegments.last, 'Site-A (restored 2026-12-11 11-30).sqlite');
    final r = await LocalStore.open(f);
    expect((await r.units()).single.code, 'UE-1');
    expect(r.projectId, isNot(store.projectId));
    await r.close();
    final f2 = await s.restore(b, Directory('${tmp.path}/projects'));
    expect(f2.path, isNot(f.path));
  });

  test('projects with the same name keep separate folders', () async {
    final s = service();
    final other = await LocalStore.create(File('${tmp.path}/projects/other.sqlite'),
        name: 'Site/A', observer: 'AE', labels: const []);
    await s.backup(store);
    final b = (await s.backup(other))!;
    await other.close();
    expect(b.sqlite.parent.uri.pathSegments.where((p) => p.isNotEmpty).last, 'Site-A (2)');
    expect((await s.list(store.projectId)).length, 1);
  });
}
