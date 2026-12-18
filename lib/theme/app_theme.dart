import 'package:flutter/material.dart';

/// AZI Cosmetics palette (same colors as the Lab 10 Figma design).
class AppTheme {
  const AppTheme._();

  static const Color rose = Color(0xFFB76E79);
  static const Color lightBackground = Color(0xFFFFF9F8);
  static const Color darkBackground = Color(0xFF1C1416);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: lightBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: rose,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: lightBackground,
          foregroundColor: Color(0xFF3D3032),
          centerTitle: true,
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: darkBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: rose,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: darkBackground,
          foregroundColor: Color(0xFFF3E5E5),
          centerTitle: true,
        ),
      );
}
