import 'package:flutter/material.dart';

/// "Bright garnet" palette.
const dtrGarnet = Color(0xFF8E2A3B);
const dtrGarnetDark = Color(0xFF6A1D2B);
const dtrWheat = Color(0xFFD9B98A);
const dtrBone = Color(0xFFF4EEE6);
const dtrInk = Color(0xFF2A1A1C);

final _radius = BorderRadius.circular(6);

ThemeData buildTheme(Brightness brightness) {
  final light = brightness == Brightness.light;
  var scheme = ColorScheme.fromSeed(seedColor: dtrGarnet, brightness: brightness);
  if (light) {
    scheme = scheme.copyWith(
      primary: dtrGarnet,
      onPrimary: Colors.white,
      primaryContainer: dtrGarnetDark,
      onPrimaryContainer: Colors.white,
      secondary: dtrWheat,
      onSecondary: dtrInk,
      surface: dtrBone,
      onSurface: dtrInk,
    );
  }
  final shape = RoundedRectangleBorder(borderRadius: _radius);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: light ? dtrBone : null,
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: light ? dtrGarnetDark : null,
      foregroundColor: light ? Colors.white : null,
      elevation: 0,
    ),
    tabBarTheme: light
        ? const TabBarThemeData(
            labelColor: Colors.white,
            unselectedLabelColor: dtrWheat,
            indicatorColor: dtrWheat,
            dividerColor: Colors.transparent,
          )
        : null,
    cardTheme: CardThemeData(elevation: 1, shape: shape, color: light ? Colors.white : null),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: shape)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: shape)),
    elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(shape: shape, elevation: 1)),
    dialogTheme: DialogThemeData(shape: shape),
    inputDecorationTheme: InputDecorationTheme(border: OutlineInputBorder(borderRadius: _radius)),
  );
}
