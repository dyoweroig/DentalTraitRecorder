import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/ui/label_editor_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('an existing label keeps its level', (tester) async {
    LabelDef? saved;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => saved = await showLabelEditor(context,
              initial: const LabelDef(id: 'site', name: 'Site', level: LabelLevel.individual)),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('level-tooth')), findsNothing);
    expect(find.text('Individual (cannot be changed once the label exists)'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(saved!.level, LabelLevel.individual);
  });
}
