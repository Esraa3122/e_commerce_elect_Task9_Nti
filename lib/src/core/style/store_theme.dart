import 'package:flutter/material.dart';

const storeInk = Color(0xff142e29);
const storeCanvas = Color(0xfff6f6ef);
const storeAccent = Color(0xffc4ee82);

ThemeData storeTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: const Color(0xff226454))
      .copyWith(
        primary: const Color(0xff1c6251),
        surface: storeCanvas,
        onSurface: storeInk,
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: storeCanvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: storeCanvas,
      foregroundColor: storeInk,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
