import 'dart:io';

import 'package:dental_trait_recorder/catalog/catalog.dart';
import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/state/backup_settings.dart';
import 'package:dental_trait_recorder/state/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('closing waits for a running backup, then closes the file', () async {
    final dir = Directory.systemTemp.createTempSync('dtr_close');
    SharedPreferences.setMockInitialValues({'backup_daily': false});
    final catalog = Catalog.fromJson(File('assets/traits/traits.json').readAsStringSync());
    final c = ProviderContainer(overrides: [
      projectsDirProvider.overrideWith((ref) async => dir),
      catalogProvider.overrideWith((ref) async => catalog),
    ]);
    final store = await LocalStore.create(File('${dir.path}/p.sqlite'), name: 'P', observer: 'AE', labels: const []);
    await store.addUnit(UnitKind.individual, 'UE-1');
    c.read(storeProvider.notifier).set(store);

    final service = await c.read(backupServiceProvider.future);
    final running = service.backup(store);
    await closeProject(c.read(storeProvider.notifier), service);

    final b = (await running)!;
    expect(b.sqlite.lengthSync(), greaterThan(0));
    expect(b.xlsx.lengthSync(), greaterThan(0));
    expect(c.read(storeProvider), isNull);
    expect(() => store.units(), throwsA(anything));
    // The file is released: it can be deleted.
    File('${dir.path}/p.sqlite').deleteSync();
    c.dispose();
    dir.deleteSync(recursive: true);
  });
}
