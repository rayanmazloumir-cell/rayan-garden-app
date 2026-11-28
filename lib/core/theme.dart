import 'package:flutter/material.dart';
import 'colors.dart';

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: C.forest, brightness: Brightness.light).copyWith(
    primary: C.forest,
    onPrimary: C.ivory,
    secondary: C.gold,
    surface: C.ivory,
    onSurface: C.ink,
    error: C.danger,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  OutlineInputBorder border(Color c, [double w = 1]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c, width: w));
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: C.ivory,
    textTheme: ThemeData.light().textTheme.apply(bodyColor: C.ink, displayColor: C.ink),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: C.ivory,
      indicatorColor: C.champ,
      surfaceTintColor: Colors.transparent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: C.forest,
        foregroundColor: C.ivory,
        minimumSize: const Size(0, 50),
        shape: shape,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: C.forest,
        side: const BorderSide(color: C.gold),
        minimumSize: const Size(0, 50),
        shape: shape,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: border(C.line),
      enabledBorder: border(C.line),
      focusedBorder: border(C.gold, 1.6),
      errorBorder: border(C.danger),
      focusedErrorBorder: border(C.danger, 1.6),
    ),
  );
}
