import 'dart:io';

import 'package:dental_trait_recorder/data/default_labels.dart';
import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('default labels', () {
    final d = defaultLabels();
    expect(d.where((l) => l.level == LabelLevel.individual).map((l) => l.name),
        ['Site', 'Context / burial', 'Period', 'Collection', 'Sex', 'Age group']);
    expect(d.where((l) => l.level == LabelLevel.tooth).map((l) => l.name), ['Wear', 'Preservation', 'Notes']);
    expect(d.firstWhere((l) => l.name == 'Sex').options, ['F', 'M', 'Probable F', 'Probable M', 'Indeterminate']);
    expect(d.firstWhere((l) => l.name == 'Wear').options, ['1', '2', '3', '4', '5', '6', '7', '8']);
    expect(d.every((l) => !l.required), isTrue);
    expect(d.map((l) => l.id).toSet(), hasLength(9));
  });

  test('label usage, reorder and delete', () async {
    final dir = Directory.systemTemp.createTempSync('dtr_labels');
    final s = await LocalStore.create(File('${dir.path}/p.sqlite'), name: 'T', observer: 'AE', labels: defaultLabels());
    final site = (await s.labels()).firstWhere((l) => l.name == 'Site');
    await s.addUnit(UnitKind.individual, 'UE-1', labels: {site.id: 'A'});
    await s.addUnit(UnitKind.individual, 'UE-2', labels: {site.id: 'B'});
    await s.addUnit(UnitKind.individual, 'UE-3', labels: {site.id: ''});
    expect(await s.labelUsage(site.id), 2);

    final ids = (await s.labels()).map((l) => l.id).toList();
    await s.reorderLabels([...ids.skip(1), ids.first]);
    expect((await s.labels()).last.name, 'Site');

    await s.deleteLabel(site.id);
    expect((await s.labels()).map((l) => l.name), isNot(contains('Site')));
    expect((await s.units()).every((u) => !u.labels.containsKey(site.id)), isTrue);
    await s.close();
    dir.deleteSync(recursive: true);
  });
}
