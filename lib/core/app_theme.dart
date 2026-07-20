import 'package:flutter/material.dart';

class AppTheme {
  // =========================
  // LIGHT
  // =========================

  static const Color lightBackground =
      Color(0xFFF7F8FA);

  static const Color lightCard =
      Colors.white;

  static const Color lightText =
      Color(0xFF1B1F2A);

  // =========================
  // DARK THEMES
  // =========================

  static const List<Color> darkThemes = [
    Color(0xFF121212), // preto
    Color(0xFF1A1D24), // azul escuro
    Color(0xFF1E1E2E), // roxo dark
    Color(0xFF102027), // teal dark
    Color(0xFF2B1B17), // marrom dark
  ];

  static Color getDarkBackground(
    int index,
  ) {
    return darkThemes[index.clamp(
      0,
      darkThemes.length - 1,
    )];
  }

  static Color getCardColor(
    bool dark,
    int themeIndex,
  ) {
    if (!dark) {
      return Colors.white;
    }

    final base =
        getDarkBackground(themeIndex);

    return Color.lerp(
          base,
          Colors.white,
          0.05,
        ) ??
        base;
  }

  static Color getTextColor(
    bool dark,
  ) {
    return dark
        ? const Color(0xFFE8ECF3)
        : const Color(0xFF1B1F2A);
  }

  static Color getSecondaryText(
    bool dark,
  ) {
    return dark
        ? Colors.white70
        : Colors.black54;
  }

  static Color getBorderColor(
    bool dark,
  ) {
    return dark
        ? Colors.white10
        : Colors.black12;
  }
}