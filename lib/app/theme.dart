import 'package:flutter/material.dart';

/// Geçici tema — renk/marka isim seçilince netleşecek.
abstract final class AppTheme {
  static const _seed = Color(0xFF2E7D6B);

  static ThemeData light() => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
        useMaterial3: true,
      );

  static ThemeData dark() => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      );
}
