import 'dart:io';

import 'package:dental_trait_recorder/cloud/cloud_connection.dart';
import 'package:dental_trait_recorder/cloud/records.dart';
import 'package:dental_trait_recorder/help/help_button.dart';
import 'package:dental_trait_recorder/help/help_content.dart';
import 'package:dental_trait_recorder/help/open_guide.dart';
import 'package:dental_trait_recorder/state/cloud_providers.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/ui/connect_screen.dart';
import 'package:dental_trait_recorder/ui/entry/entry_screen.dart';
import 'package:dental_trait_recorder/ui/home_screen.dart';
import 'package:dental_trait_recorder/ui/members_screen.dart';
import 'package:dental_trait_recorder/ui/new_project_screen.dart';
import 'package:dental_trait_recorder/ui/sign_in_screen.dart';
import 'package:dental_trait_recorder/ui/unit_sheet.dart';
import 'package:dental_trait_recorder/ui/workspace_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dental_trait_recorder/platform.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_auth.dart';
import '../support/fake_cloud_api.dart';
import '../support/ui_harness.dart';

void main() {
  final h = Harness();
  setUp(h.setUp);
  tearDown(h.tearDown);

  Future<void> expectHelp(WidgetTester tester, HelpTopic topic) async {
    expect(find.byKey(const Key('help')), findsOneWidget, reason: topic.name);
    await tester.tap(find.byKey(const Key('help')));
    await tester.pumpAndSettle();
    expect(find.text(helpTexts[topic]!.points.first.body), findsOneWidget, reason: topic.name);
    await tester.tap(find.byKey(const Key('help-close')));
    await tester.pumpAndSettle();
  }

  test('every screen has a title, a short tip and a few points, in plain words', () {
    for (final t in HelpTopic.values) {
      final text = helpTexts[t]!;
      expect(text.title, isNotEmpty, reason: t.name);
      expect(text.tip.length, inInclusiveRange(20, 140), reason: t.name);
      expect(text.points.length, inInclusiveRange(2, 6), reason: t.name);
      final all = [text.title, text.tip, for (final p in text.points) '${p.heading} ${p.body}'].join(' ');
      for (final bad in ['—', 'service_role', 'TODO']) {
        expect(all, isNot(contains(bad)), reason: t.name);
      }
    }
  });

  test('on a phone, help does not promise what only a computer does', () {
    debugOverrideMobile = true;
    addTearDown(() => debugOverrideMobile = null);
    for (final t in [HelpTopic.home, HelpTopic.units, HelpTopic.settings]) {
      final text = helpFor(t);
      final all = [text.tip, for (final p in text.points) p.body].join(' ');
      for (final bad in ['you do not need an account', 'New project creates', 'Open project', 'this computer',
          'saves a copy every day', 'Share with a team']) {
        expect(all, isNot(contains(bad)), reason: t.name);
      }
      expect(text.tip.length, inInclusiveRange(20, 140), reason: t.name);
    }
    expect([for (final p in helpFor(HelpTopic.settings).points) p.body].join(), contains('on a computer'));
    debugOverrideMobile = null;
    expect(helpFor(HelpTopic.home), helpTexts[HelpTopic.home]);
  });

  testWidgets('the first-run question cannot be skipped with Back', (tester) async {
    SharedPreferences.setMockInitialValues({'backup_daily': false});
    await h.pump(tester, const HomeScreen(), size: const Size(390, 844));
    expect(find.text('Who is observing?'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Who is observing?'), findsOneWidget);
  });

  testWidgets('each screen opens its own help', (tester) async {
    final u = (await tester.runAsync(() => h.store.addUnit(UnitKind.individual, 'UE-1')))!;
    final api = FakeCloudApi(FakeServer(), 'a@example.org');
    await api.createProject(const ProjectDef(id: 'p', name: 'P', labels: [], activeTraits: {}, version: 0));
    final screens = <HelpTopic, Widget>{
      HelpTopic.home: const HomeScreen(),
      HelpTopic.newProject: const NewProjectScreen(),
      HelpTopic.connect: const ConnectScreen(),
      HelpTopic.signIn: SignInScreen(auth: FakeAuth()),
      HelpTopic.entry: const EntryScreen(),
      HelpTopic.unit: UnitSheet(unitId: u.id),
      HelpTopic.members: MembersScreen(api: api, projectId: 'p'),
    };
    for (final s in screens.entries) {
      await h.pump(tester, s.value);
      await expectHelp(tester, s.key);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('in the project, help follows the tab', (tester) async {
    await h.pump(tester, const WorkspaceScreen());
    await expectHelp(tester, HelpTopic.units);
    await tester.tap(find.text('Summary'));
    await settle(tester);
    await expectHelp(tester, HelpTopic.summary);
    await tester.tap(find.text('Settings'));
    await settle(tester);
    await expectHelp(tester, HelpTopic.settings);
  });

  testWidgets('the guide opens from help, and a problem is told', (tester) async {
    var opened = 0;
    String? problem;
    await h.pump(tester, const Scaffold(body: HelpButton(HelpTopic.home)), overrides: [
      openGuideProvider.overrideWithValue(() async {
        opened++;
        return problem;
      }),
    ]);
    await tapKey(tester, 'help');
    await tapKey(tester, 'open-guide');
    expect(opened, 1);
    problem = r'No PDF viewer found. The guide is at C:\x\user-guide.pdf';
    await tapKey(tester, 'open-guide');
    expect(find.text(problem), findsOneWidget);
  });

  test('without a PDF viewer the message names the file, which is there', () async {
    final message = await openGuide(
        pdf: () async => [1, 2, 3], folder: () async => h.dir, open: (_) async => false);
    expect(message, startsWith('No PDF viewer found. The guide is at '));
    expect(File(message!.split(' is at ').last).readAsBytesSync(), [1, 2, 3]);
    expect(await openGuide(pdf: () async => [1], folder: () async => h.dir, open: (_) async => true), isNull);
  });

  testWidgets('About shows the version and how to cite', (tester) async {
    await h.pump(tester, const Scaffold(body: HelpButton(HelpTopic.home)));
    await tapKey(tester, 'help');
    await tapFinder(tester, find.text('About'));
    expect(find.textContaining('1.0.0'), findsWidgets);
    expect(find.text('Dyowe Roig, A. E. (2026). Dental Trait Recorder (version 1.0.0).'), findsOneWidget);
    expect(find.text('Licences'), findsOneWidget);
  });

  testWidgets('help also opens on a phone', (tester) async {
    await h.pump(tester, const HomeScreen(), size: const Size(390, 844), overrides: [
      runtimeCloudProvider.overrideWith(() => RuntimeCloudNotifier(const RuntimeCloud(
          CloudConnection(url: 'https://your-project.supabase.co', anonKey: 'sb_publishable_x'), null))),
    ]);
    await expectHelp(tester, HelpTopic.home);
    expect(tester.takeException(), isNull);
  });
}
