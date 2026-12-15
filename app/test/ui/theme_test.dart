import 'package:dental_trait_recorder/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('theme uses the garnet palette', () {
    final t = buildTheme(Brightness.light);
    expect(t.scaffoldBackgroundColor, dtrBone);
    expect(t.colorScheme.primary, dtrGarnet);
    expect(t.colorScheme.secondary, dtrWheat);
    expect(t.colorScheme.onSurface, dtrInk);
  });

  test('tabs on the dark garnet app bar are readable', () {
    final t = buildTheme(Brightness.light);
    expect(t.tabBarTheme.labelColor, Colors.white);
    expect(t.tabBarTheme.unselectedLabelColor, dtrWheat);
    expect(t.tabBarTheme.indicatorColor, dtrWheat);
  });
}
