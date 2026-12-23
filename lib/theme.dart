import 'package:flutter/material.dart';

/// Colours, type and shapes shared by every screen.
abstract final class AppColors {
  /// Hero fields.
  static const coral = Color(0xFFFD8275);

  /// Add buttons and totals.
  static const butter = Color(0xFFFFD34E);

  /// The one main action on a screen.
  static const tomato = Color(0xFFC9261F);

  /// Text and selected states.
  static const ink = Color(0xFF2A0F14);

  /// Quiet controls.
  static const blush = Color(0xFFFFF0ED);

  /// Outlines.
  static const line = Color(0xFFF0E0DE);

  /// Secondary text.
  static const muted = Color(0xFF75595C);
}

abstract final class AppSizes {
  static const margin = 20.0;
  static const tapTarget = 44.0;
  static const photoRadius = 24.0;
  static const sheetRadius = 36.0;

  /// On tablets and the web the app stays phone-shaped.
  static const maxWidth = 480.0;
}

abstract final class AppText {
  /// Gabarito: names, prices and headings.
  static TextStyle display(double size, {int weight = 600, double? height}) =>
      _style('Gabarito', size, weight, height ?? 1.2);

  /// Figtree: descriptions, labels and everything else.
  static TextStyle body(
    double size, {
    int weight = 400,
    double? height,
    Color color = AppColors.ink,
  }) => _style('Figtree', size, weight, height ?? 1.4).copyWith(color: color);

  // Both fonts are variable, so the weight axis is set along with fontWeight.
  static TextStyle _style(
    String family,
    double size,
    int weight,
    double height,
  ) => TextStyle(
    fontFamily: family,
    fontSize: size,
    height: height,
    letterSpacing: 0,
    color: AppColors.ink,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    fontVariations: [FontVariation.weight(weight.toDouble())],
  );
}

ThemeData buildTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.tomato,
    primary: AppColors.tomato,
    surface: Colors.white,
    onSurface: AppColors.ink,
  ),
  scaffoldBackgroundColor: Colors.white,
  fontFamily: 'Figtree',
  // Desktop and web would otherwise shrink buttons below the tap target size.
  visualDensity: VisualDensity.standard,
);
