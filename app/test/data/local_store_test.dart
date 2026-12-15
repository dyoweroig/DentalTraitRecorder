import 'dart:async';
import 'dart:io';

import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  late File file;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('dtr_store');
    file = File('${dir.path}/p.sqlite');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Tooth draft(String unitId, {Map<String, Object> scores = const {}}) => Tooth(
        id: '',
        unitId: unitId,
        dentition: Dentition.permanent,
        jaw: Jaw.upper,
        side: Side.right,
        type: ToothType.i1,
        scores: scores,
      );

  test('units, teeth and scores survive a reopen', () async {
    final s = await LocalStore.create(file, name: 'Test', observer: 'AE', labels: const []);
    final u = await s.addUnit(UnitKind.individual, 'UE-104', labels: {'site': 'A'});
    await s.addTooth(draft(u.id, scores: {'shoveling': 3, 'winging': notObservable}));
    await s.close();

    final r = await LocalStore.open(file);
    expect(r.projectName, 'Test');
    expect(r.observer, 'AE');
    final units = await r.units();
    expect(units.single.code, 'UE-104');
    expect(units.single.kind, UnitKind.individual);
    expect(units.single.labels, {'site': 'A'});
    final teeth = await r.teethOf(units.single.id);
    expect(teeth.single.scores, {'shoveling': 3, 'winging': 'NO'});
    expect(teeth.single.type, ToothType.i1);
    expect((await r.unitByCode('ue-104'))?.id, units.single.id);
    await r.close();
  });

  test('unit codes are unique, ignoring case and spaces', () async {
    final s = await LocalStore.create(file, name: 'Test', observer: 'AE', labels: const []);
    await s.addUnit(UnitKind.individual, 'UE-104');
    expect(() => s.addUnit(UnitKind.isolated, ' ue-104 '), throwsA(isA<DuplicateUnitCode>()));
    await s.close();
  });

  test('deleting a unit hides it and its teeth', () async {
    final s = await LocalStore.create(file, name: 'Test', observer: 'AE', labels: const []);
    final u = await s.addUnit(UnitKind.individual, 'UE-1');
    await s.addTooth(draft(u.id));
    await s.deleteUnit(u.id);
    expect(await s.units(), isEmpty);
    expect(await s.allTeeth(), isEmpty);
    await s.addUnit(UnitKind.individual, 'UE-1'); // code free again
    await s.close();
  });

  test('changes fires after a write and active traits default to all', () async {
    final s = await LocalStore.create(file, name: 'Test', observer: 'AE', labels: const []);
    expect(s.activeTraits, isEmpty);
    final u = await s.addUnit(UnitKind.individual, 'UE-1');
    final t = await s.addTooth(draft(u.id));
    final fired = Completer<void>();
    final sub = s.changes.listen((_) => fired.isCompleted ? null : fired.complete());
    await s.saveTooth(t.copyWith(scores: {'shoveling': 2}));
    await fired.future.timeout(const Duration(seconds: 2));
    await sub.cancel();
    expect((await s.allTeeth()).single.scores, {'shoveling': 2});
    await s.setActiveTraits({'shoveling'});
    expect(s.activeTraits, {'shoveling'});
    await s.close();
  });
}
