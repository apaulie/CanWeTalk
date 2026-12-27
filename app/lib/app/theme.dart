import 'package:flutter/material.dart';

// Calm, low-contrast palette: nothing in this app should feel urgent.
const _seedColor = Color(0xFF5B7F7A);

// Full-width buttons, 48 px tall, so they are easy to tap.
const _buttonMinimumSize = Size.fromHeight(48);

ThemeData buildTheme(Brightness brightness) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: _seedColor,
    brightness: brightness,
  );

  return ThemeData(
    colorScheme: colorScheme,
    useMaterial3: true,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    cardTheme: const CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: _buttonMinimumSize),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: _buttonMinimumSize),
    ),
  );
}
