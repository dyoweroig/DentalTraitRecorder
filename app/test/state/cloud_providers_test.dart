import 'dart:io';

import 'package:dental_trait_recorder/cloud/cloud_api.dart';
import 'package:dental_trait_recorder/cloud/records.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/data/registry.dart';
import 'package:dental_trait_recorder/platform.dart';
import 'package:dental_trait_recorder/state/cloud_providers.dart';
import 'package:dental_trait_recorder/state/providers.dart';
import 'package:dental_trait_recorder/state/writer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_cloud_api.dart';
import '../support/ui_harness.dart';

void main() {
  final h = Harness();
  setUp(h.setUp);
  tearDown(() async {
    debugOverrideMobile = null;
    await h.tearDown();
  });

  ProviderContainer container({CloudApi? api}) {
    final c = ProviderContainer(overrides: [
      storeProvider.overrideWith(() => OpenStore(h.store)),
      cloudApiProvider.overrideWithValue(api),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  test('a local project is always owned', () async {
    expect(await container().read(currentRoleProvider.future), 'owner');
  });

  test('a team project never seen offline is view-only', () async {
    await h.store.linkToCloud('p1', 'https://x.supabase.co');
    final api = FakeCloudApi(FakeServer(), 'a@uni.edu')..offline = true;
    expect(await container(api: api).read(currentRoleProvider.future), 'viewer');
  });

  test('the role is remembered for offline use', () async {
    await h.store.linkToCloud('p1', 'https://x.supabase.co');
    final server = FakeServer();
    final api = FakeCloudApi(server, 'a@uni.edu');
    await api.createProject(const ProjectDef(id: 'p1', name: 'P', labels: [], activeTraits: {}, version: 0));
    expect(await container(api: api).read(currentRoleProvider.future), 'owner');
    api.offline = true;
    expect(await container(api: api).read(currentRoleProvider.future), 'owner');
    expect(await Registry().roleFor('p1'), 'owner');
  });

  test('a team copy without its server is read-only, with a reason', () async {
    await h.store.linkToCloud('p1', 'https://x.supabase.co');
    expect(await container().read(copyGuardProvider.future),
        "This is a copy of a team project. Connect to your team's server to edit it.");
  });

  test('a team copy opened with another server is read-only', () async {
    await h.store.linkToCloud('p1', 'https://x.supabase.co');
    final c = ProviderContainer(overrides: [
      storeProvider.overrideWith(() => OpenStore(h.store)),
      cloudApiProvider.overrideWithValue(FakeCloudApi(FakeServer(), 'a@uni.edu')),
      activeServerUrlProvider.overrideWithValue('https://other.supabase.co'),
    ]);
    addTearDown(c.dispose);
    expect(await c.read(copyGuardProvider.future),
        'This project belongs to x.supabase.co. Connect to that server to edit it.');
  });

  test('copies are remembered per team project', () async {
    SharedPreferences.setMockInitialValues({});
    final r = Registry();
    await r.rememberCopy('p1', '/a/p.sqlite', 'https://x.supabase.co');
    expect(await r.copyFor('p1'), '/a/p.sqlite');
    expect(await r.serverFor('p1'), 'https://x.supabase.co');
    expect(await r.copyFor('p2'), isNull);
  });

  testWidgets('a phone save while offline shows the message and saves nothing', (tester) async {
    debugOverrideMobile = true;
    final server = FakeServer();
    final api = FakeCloudApi(server, 'a@uni.edu');
    await tester.runAsync(() async {
      await api.createProject(const ProjectDef(id: 'p1', name: 'P', labels: [], activeTraits: {}, version: 0));
      await h.store.linkToCloud('p1', 'https://x.supabase.co');
    });
    late WidgetRef widgetRef;
    late BuildContext ctx;
    await h.pump(
        tester,
        Scaffold(body: Consumer(builder: (context, ref, _) {
          widgetRef = ref;
          ctx = context;
          ref.watch(syncEngineProvider);
          return const SizedBox();
        })),
        overrides: [cloudApiProvider.overrideWithValue(api)]);
    api.offline = true;
    Unit? saved;
    await tester.runAsync(() async {
      saved = await guardedWrite(ctx, widgetRef, () => h.store.addUnit(UnitKind.individual, 'UE-1'));
    });
    await tester.pump();
    expect(saved, isNull);
    expect(find.text("You're offline. Saving needs a connection."), findsOneWidget);
    expect(await tester.runAsync(() => h.store.units()), isEmpty);
  });

  testWidgets('a desktop save in a local project runs directly', (tester) async {
    late WidgetRef widgetRef;
    late BuildContext ctx;
    await h.pump(tester, Scaffold(body: Consumer(builder: (context, ref, _) {
      widgetRef = ref;
      ctx = context;
      return const SizedBox();
    })));
    Unit? saved;
    await tester.runAsync(() async {
      saved = await guardedWrite(ctx, widgetRef, () => h.store.addUnit(UnitKind.individual, 'UE-1'));
    });
    expect(saved!.code, 'UE-1');
    expect(File(h.store.file.path).existsSync(), isTrue);
  });
}
