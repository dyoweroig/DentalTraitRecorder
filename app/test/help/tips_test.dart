import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/help/help_content.dart';
import 'package:dental_trait_recorder/ui/entry/entry_screen.dart';
import 'package:dental_trait_recorder/ui/home_screen.dart';
import 'package:dental_trait_recorder/ui/new_project_screen.dart';
import 'package:dental_trait_recorder/ui/workspace_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/ui_harness.dart';

void main() {
  final h = Harness();
  setUp(() async {
    await h.setUp();
    SharedPreferences.setMockInitialValues({'observer': 'AE', 'backup_daily': false});
  });
  tearDown(h.tearDown);

  Finder tip(HelpTopic t) => find.text(helpTexts[t]!.tip);

  /// The screen again after closing the app: new widgets and providers, same saved preferences.
  Future<void> restart(WidgetTester tester, Widget home) async {
    await tester.pumpWidget(const SizedBox());
    await h.pump(tester, home);
  }

  testWidgets('a tip shows on the first visit only, screen by screen', (tester) async {
    await h.pump(tester, const HomeScreen());
    expect(tip(HelpTopic.home), findsOneWidget);
    await tapKey(tester, 'tip-ok');
    expect(tip(HelpTopic.home), findsNothing);
    await restart(tester, const HomeScreen());
    expect(tip(HelpTopic.home), findsNothing);
    await restart(tester, const NewProjectScreen());
    expect(tip(HelpTopic.newProject), findsOneWidget);
  });

  testWidgets('No more tips hides them all; Settings brings them back', (tester) async {
    await h.pump(tester, const WorkspaceScreen());
    expect(tip(HelpTopic.units), findsOneWidget);
    await tapKey(tester, 'tip-off');
    await tester.tap(find.text('Settings'));
    await settle(tester);
    expect(tip(HelpTopic.settings), findsNothing);
    await restart(tester, const HomeScreen());
    expect(tip(HelpTopic.home), findsNothing);
    await restart(tester, const WorkspaceScreen());
    await tester.tap(find.text('Settings'));
    await settle(tester);
    await tapFinder(tester, find.text('Show tips again'));
    expect(tip(HelpTopic.settings), findsOneWidget);
    await tester.tap(find.text('Units'));
    await settle(tester);
    expect(tip(HelpTopic.units), findsOneWidget);
  });

  testWidgets('More help opens the help of that screen', (tester) async {
    await h.pump(tester, const HomeScreen());
    await tapFinder(tester, find.text('More help'));
    expect(find.text(helpTexts[HelpTopic.home]!.points.first.body), findsOneWidget);
  });

  testWidgets('the first tip waits for the observer question', (tester) async {
    SharedPreferences.setMockInitialValues({'backup_daily': false});
    await h.pump(tester, const HomeScreen());
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(tip(HelpTopic.home), findsNothing);
    await tester.enterText(find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)), 'AE');
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(tip(HelpTopic.home), findsOneWidget);
  });

  testWidgets('with double-size text on a phone, tips, help and Save stay usable', (tester) async {
    await tester.runAsync(() => h.store.addUnit(UnitKind.individual, 'UE-1'));
    final screens = [const HomeScreen(), const WorkspaceScreen(), const EntryScreen()];
    for (final s in screens) {
      await h.pump(
          tester,
          Builder(
              builder: (c) => MediaQuery(
                  data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(2)), child: s)),
          size: const Size(390, 844));
      expect(tester.takeException(), isNull, reason: '$s');
      expect(find.byKey(const Key('tip-ok')), findsOneWidget, reason: '$s');
      if (s is EntryScreen) {
        await tester.tap(find.byKey(const Key('save')), warnIfMissed: true);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byKey(const Key('help')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'help of $s');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('screen readers announce the tip', (tester) async {
    final handle = tester.ensureSemantics();
    await h.pump(tester, const HomeScreen());
    expect(
        tester.getSemantics(tip(HelpTopic.home)),
        isSemantics(isLiveRegion: true));
    handle.dispose();
  });

}
