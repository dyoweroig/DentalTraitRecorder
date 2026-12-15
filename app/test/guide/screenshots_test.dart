import 'dart:io';
import 'dart:ui' as ui;

import 'package:dental_trait_recorder/cloud/cloud_connection.dart';
import 'package:dental_trait_recorder/cloud/records.dart';
import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/export/excel_export.dart';
import 'package:dental_trait_recorder/app_info.dart';
import 'package:dental_trait_recorder/platform.dart';
import 'package:dental_trait_recorder/state/cloud_providers.dart';
import 'package:dental_trait_recorder/state/providers.dart';
import 'package:dental_trait_recorder/ui/connect_screen.dart';
import 'package:dental_trait_recorder/ui/entry/entry_screen.dart';
import 'package:dental_trait_recorder/ui/home_screen.dart';
import 'package:dental_trait_recorder/ui/members_screen.dart';
import 'package:dental_trait_recorder/ui/new_project_screen.dart';
import 'package:dental_trait_recorder/ui/sign_in_screen.dart';
import 'package:dental_trait_recorder/ui/theme.dart';
import 'package:dental_trait_recorder/ui/unit_sheet.dart';
import 'package:dental_trait_recorder/ui/workspace_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_auth.dart';
import '../support/fake_cloud_api.dart';
import '../support/ui_harness.dart';
import 'demo_project.dart';

/// Draws the app screenshots of the user guide into docs/images, from made-up data.
/// Run with DTR_SHOTS=1; skipped otherwise.
void main() {
  if (Platform.environment['DTR_SHOTS'] != '1') {
    test('screenshots', () {}, skip: 'set DTR_SHOTS=1 to draw them');
    return;
  }
  const computer = Size(1280, 800), phone = Size(390, 844);
  const conn = CloudConnection(url: 'https://your-project.supabase.co', anonKey: 'sb_publishable_example');
  late Directory dir;
  late LocalStore store;
  late FakeServer server;
  late FakeCloudApi api;
  final auth = FakeAuth();

  setUpAll(() async {
    final fonts = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    Future<void> load(String family, List<String> files) async {
      final l = FontLoader(family);
      for (final f in files) {
        l.addFont(File('$fonts/$f').readAsBytes().then((b) => ByteData.view(b.buffer)));
      }
      await l.load();
    }

    const text = ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf'];
    for (final family in ['Roboto', 'Arial', 'sans-serif', 'Segoe UI']) {
      await load(family, text);
    }
    await load('MaterialIcons', ['materialicons-regular.otf']);
  });

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('dtr_shots');
    SharedPreferences.setMockInitialValues({'observer': 'AB', 'tips_on': false, 'backup_daily': false});
    store = await demoProject(dir, testCatalog);
    server = FakeServer();
    api = FakeCloudApi(server, 'ana@example.org');
    await auth.signIn('ana@example.org', auth.password);
  });
  tearDown(() async {
    debugOverrideMobile = null;
    await store.close();
    dir.deleteSync(recursive: true);
  });

  final shot = GlobalKey();

  Future<void> pump(WidgetTester tester, Widget home,
      {Size size = computer, bool team = false, bool signedIn = true}) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final overrides = <Override>[
      storeProvider.overrideWith(() => OpenStore(store)),
      catalogProvider.overrideWith((ref) async => testCatalog),
      projectsDirProvider.overrideWith((ref) async => dir),
      if (team) ...[
        runtimeCloudProvider.overrideWith(() => RuntimeCloudNotifier(const RuntimeCloud(conn, null))),
        authServiceProvider.overrideWithValue(signedIn ? auth : FakeAuth()),
        cloudApiProvider.overrideWithValue(api),
      ],
    ];
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(ProviderScope(
      overrides: overrides,
      child: RepaintBoundary(
        key: shot,
        child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), home: home),
      ),
    ));
    await settle(tester);
    await settle(tester);
  }

  Future<void> save(WidgetTester tester, String name) async {
    // Tests draw shadows as black outlines unless told not to.
    debugDisableShadows = false;
    shot.currentContext!.findRenderObject()!.visitChildren(_repaint);
    await settle(tester);
    expect(tester.takeException(), isNull);
    await tester.runAsync(() async {
      final image = await (shot.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('../docs/images/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
    debugDisableShadows = true;
  }

  Future<void> fillTooth(WidgetTester tester) async {
    await tapKey(tester, 'unit-mode-new individual');
    await tester.enterText(find.byKey(const Key('unit-code')), 'T1-09');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    for (final k in ['jaw-upper', 'side-right', 'type-m1', 'grade-metacone-5', 'grade-hypocone-4', 'no-bifurcated_hypocone']) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
      await tapKey(tester, k);
    }
  }

  Future<void> linkTeam(WidgetTester tester) => tester.runAsync(() async {
        await api.createProject(ProjectDef(
            id: 'p1', name: 'Demo necropolis', labels: await store.labels(), activeTraits: const {}, version: 0));
        await api.setMember('p1', 'ben@example.org', 'editor');
        await store.linkToCloud('p1', conn.url);
      });

  testWidgets('home', (tester) async {
    await tester.runAsync(() => SharedPreferences.getInstance().then((p) => p.setStringList('recent_projects', [
          r'{"path":"C:\\Users\\Ana\\Documents\\Dental Trait Recorder\\Demo necropolis.sqlite","name":"Demo necropolis","openedAt":"2026-12-10T10:20:00.000"}',
        ])));
    await pump(tester, const HomeScreen());
    await save(tester, 'home');
  });

  testWidgets('new project', (tester) async {
    await pump(tester, const NewProjectScreen());
    await tester.enterText(find.byKey(const Key('project-name')), 'Demo necropolis');
    FocusManager.instance.primaryFocus?.unfocus();
    await save(tester, 'new-project');
  });

  testWidgets('entry and trait info', (tester) async {
    await pump(tester, const EntryScreen());
    await fillTooth(tester);
    for (final heading in ['Tooth', 'Traits']) {
      await Scrollable.ensureVisible(tester.element(find.text(heading)));
    }
    await save(tester, 'entry');
    await tapKey(tester, 'info-hypocone');
    await save(tester, 'trait-info');
  });

  testWidgets('project tabs', (tester) async {
    await pump(tester, const WorkspaceScreen());
    await save(tester, 'units');
    await tester.tap(find.text('Summary'));
    await save(tester, 'summary');
    await tester.tap(find.text('Settings'));
    await save(tester, 'settings-labels');
  });

  testWidgets('unit', (tester) async {
    final u = (await tester.runAsync(() => store.unitByCode('T1-04')))!;
    await pump(tester, UnitSheet(unitId: u.id));
    await save(tester, 'unit');
  });

  testWidgets('connect and sign in', (tester) async {
    await pump(tester, const ConnectScreen());
    await save(tester, 'connect');
    await pump(tester, SignInScreen(auth: auth), team: true);
    await tester.enterText(find.byKey(const Key('auth-email')), 'ana@example.org');
    await tester.enterText(find.byKey(const Key('auth-password')), 'example password');
    FocusManager.instance.primaryFocus?.unfocus();
    await save(tester, 'sign-in');
  });

  testWidgets('members', (tester) async {
    await linkTeam(tester);
    await pump(tester, MembersScreen(api: api, projectId: 'p1'), team: true);
    await save(tester, 'members');
  });

  testWidgets('conflict', (tester) async {
    await linkTeam(tester);
    final t = DateTime.utc(2026);
    await tester.runAsync(() async {
      await api.pushUnit(
          'p1',
          UnitRecord(
              unit: const Unit(id: 'x', kind: UnitKind.individual, code: 'T1-09'),
              createdBy: 'BN', createdAt: t, modifiedAt: t, version: 1, deleted: false),
          baseVersion: 0);
      await store.addUnit(UnitKind.individual, 'T1-09');
    });
    await pump(tester, const WorkspaceScreen(), team: true);
    await waitFor(tester, () => find.text('1 conflict').evaluate().isNotEmpty);
    await tester.tap(find.text('1 conflict'));
    await save(tester, 'conflict');
  });

  testWidgets('phone', (tester) async {
    debugOverrideMobile = true;
    await linkTeam(tester);
    await pump(tester, const WorkspaceScreen(), size: phone, team: true);
    await waitFor(tester, () => find.text('Synced').evaluate().isNotEmpty);
    await save(tester, 'phone-units');
    await tester.tap(find.text('New entry'));
    await settle(tester);
    await fillTooth(tester);
    await tester.ensureVisible(find.byKey(const Key('grade-metacone-5')));
    await save(tester, 'phone-entry');
  });

  test('workbook for the Excel picture', () async {
    final f = await exportWorkbook(store, testCatalog, Directory('build')..createSync(),
        appVersion: appVersion, now: DateTime(2026, 12, 14));
    File('build/guide-demo.xlsx').writeAsBytesSync(f.readAsBytesSync());
    f.deleteSync();
  });
}

void _repaint(RenderObject o) {
  o.markNeedsPaint();
  o.visitChildren(_repaint);
}
