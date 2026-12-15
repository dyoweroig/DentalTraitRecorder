import 'dart:io';

import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('dtr_open'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> refused(File f) async {
    final before = f.readAsBytesSync();
    await expectLater(
        LocalStore.open(f),
        throwsA(isA<NotAProject>().having((e) => e.toString(), 'message',
            'This file is not a Dental Trait Recorder project, or it is damaged.')));
    expect(f.readAsBytesSync(), before);
    expect(dir.listSync(), hasLength(1), reason: 'nothing left beside it');
  }

  test('a text file called .sqlite', () => refused(File('${dir.path}/a.sqlite')..writeAsStringSync('hello ' * 50)));

  test('an empty file', () => refused(File('${dir.path}/a.sqlite')..createSync()));

  test('a database of another program', () async {
    final f = File('${dir.path}/a.sqlite');
    sqlite3.open(f.path)
      ..execute('CREATE TABLE photos (id INTEGER); INSERT INTO photos VALUES (1);')
      ..close();
    await refused(f);
  });

  test('a project cut short while copying', () async {
    final whole = File('test/fixtures/plan1_project.sqlite').readAsBytesSync();
    await refused(File('${dir.path}/a.sqlite')..writeAsBytesSync(whole.sublist(0, whole.length ~/ 2)));
  });

  test('a project whose last save was cut off opens, as it was before that save', () async {
    final live = File('test/fixtures/plan1_project.sqlite').copySync('${dir.path}/live.sqlite');
    final cut = File('${dir.path}/cut.sqlite');
    final db = sqlite3.open(live.path)
      ..execute('PRAGMA cache_size = 1')
      ..execute('BEGIN')
      ..execute("UPDATE units SET code = 'half saved'")
      ..execute('CREATE TABLE filler (x)')
      ..execute('WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 2000) '
          'INSERT INTO filler SELECT randomblob(500) FROM n');
    live.copySync(cut.path);
    File('${live.path}-journal').copySync('${cut.path}-journal');
    db
      ..execute('ROLLBACK')
      ..close();

    final s = await LocalStore.open(cut);
    final before = await LocalStore.open(live);
    expect((await s.units()).single.code, (await before.units()).single.code);
    expect((await s.units()).single.code, isNot('half saved'));
    await s.close();
    await before.close();
  });

  test('a project another program is writing to is not called damaged', () async {
    final f = File('test/fixtures/plan1_project.sqlite').copySync('${dir.path}/a.sqlite');
    final other = sqlite3.open(f.path)..execute('BEGIN EXCLUSIVE');
    await expectLater(LocalStore.open(f), throwsA(isA<ProjectInUse>()));
    other
      ..execute('ROLLBACK')
      ..close();
  });

  test('a real project still opens', () async {
    final s = await LocalStore.open(File('test/fixtures/plan1_project.sqlite').copySync('${dir.path}/a.sqlite'));
    expect(await s.units(), hasLength(1));
    await s.close();
  });
}
