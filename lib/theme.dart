import 'package:flutter/material.dart';

/// Palette taken from the plant-app inspiration: deep forest green with sage / lime accents.
class C {
  static const bg = Color(0xFF0A1C16);
  static const ink = Color(0xFF0E2820);
  static const sage = Color(0xFFA7C48A);
  static const lime = Color(0xFFD4E9B6);
  static const text = Colors.white;
  static const muted = Color(0xCCFFFFFF);
  static const faint = Color(0xA6FFFFFF);
  static const ok = Color(0xFF86D69B);
  static const warn = Color(0xFFF0C26B);
  static const bad = Color(0xFFEE7D7D);
  static const info = Color(0xFF7FC8D6);
}

class T {
  static const h1 = TextStyle(
      fontFamily: 'SFProDisplay', fontSize: 34, fontWeight: FontWeight.w700, color: C.text, height: 1.1, letterSpacing: -.6);
  static const h2 = TextStyle(
      fontFamily: 'SFProDisplay', fontSize: 22, fontWeight: FontWeight.w700, color: C.text, letterSpacing: -.3);
  static const h3 = TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: C.text);
  static const body = TextStyle(fontSize: 15, height: 1.4, color: C.muted);
  static const bodyW = TextStyle(fontSize: 15, height: 1.4, color: C.text);
  static const cap = TextStyle(fontSize: 13, color: C.faint, height: 1.3);
  static const label = TextStyle(
      fontSize: 12, fontWeight: FontWeight.w700, color: C.sage, letterSpacing: 1.1);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: C.sage,
    brightness: Brightness.dark,
    surface: C.ink,
  ).copyWith(primary: C.lime, onPrimary: C.ink);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    fontFamily: 'SFProText',
    textTheme: Typography.whiteMountainView
        .apply(bodyColor: C.text, displayColor: C.text, fontFamily: 'SFProText'),
    dialogTheme: const DialogThemeData(backgroundColor: C.ink),
    datePickerTheme: const DatePickerThemeData(backgroundColor: C.ink),
  );
}
