import 'package:flutter/material.dart';

class AppThemeModel {
  final String name;

  final Color primaryColor;

  final Color backgroundColor;

  final Color surfaceColor;

  final Color textColor;

  final Color secondaryTextColor;

  final Color accentColor;

  final bool isDark;

  const AppThemeModel({
    required this.name,
    required this.primaryColor,
    required this.backgroundColor,
    required this.surfaceColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.accentColor,
    required this.isDark,
  });
}

class ThemeController extends ChangeNotifier {
  // =========================
  // TEMAS
  // =========================

  final List<AppThemeModel> themes = [
    // =====================
    // DARK BLUE
    // =====================

    const AppThemeModel(
      name: 'Dark Blue',

      primaryColor:
          Color(0xFF4A6FFF),

      backgroundColor:
          Color(0xFF12151C),

      surfaceColor:
          Color(0xFF1B202B),

      textColor:
          Color(0xFFE8ECF3),

      secondaryTextColor:
          Color(0xFF9CA3AF),

      accentColor:
          Color(0xFF6C63FF),

      isDark: true,
    ),

    // =====================
    // LIGHT
    // =====================

    const AppThemeModel(
      name: 'Light',

      primaryColor:
          Color(0xFF4A6FFF),

      backgroundColor:
          Color(0xFFF7F8FA),

      surfaceColor:
          Colors.white,

      textColor:
          Color(0xFF111827),

      secondaryTextColor:
          Color(0xFF6B7280),

      accentColor:
          Color(0xFF6C63FF),

      isDark: false,
    ),

    // =====================
    // SEPIA
    // =====================

    const AppThemeModel(
      name: 'Sepia',

      primaryColor:
          Color(0xFF8B6B3F),

      backgroundColor:
          Color(0xFFF4ECD8),

      surfaceColor:
          Color(0xFFFFF8E7),

      textColor:
          Color(0xFF3E2F1C),

      secondaryTextColor:
          Color(0xFF6E5A3C),

      accentColor:
          Color(0xFFB08968),

      isDark: false,
    ),

    // =====================
    // OLED
    // =====================

    const AppThemeModel(
      name: 'OLED',

      primaryColor:
          Color(0xFF00E5FF),

      backgroundColor:
          Colors.black,

      surfaceColor:
          Color(0xFF0A0A0A),

      textColor:
          Color(0xFFE5E7EB),

      secondaryTextColor:
          Color(0xFF9CA3AF),

      accentColor:
          Color(0xFF00E5FF),

      isDark: true,
    ),

    // =====================
    // SOFT GREEN
    // =====================

    const AppThemeModel(
      name: 'Soft Green',

      primaryColor:
          Color(0xFF3FA796),

      backgroundColor:
          Color(0xFFF0FAF7),

      surfaceColor:
          Colors.white,

      textColor:
          Color(0xFF102A27),

      secondaryTextColor:
          Color(0xFF5F7A76),

      accentColor:
          Color(0xFF3FA796),

      isDark: false,
    ),
  ];

  // =========================
  // TEMA ATUAL
  // =========================

  int _currentThemeIndex = 0;

  AppThemeModel get currentTheme =>
      themes[_currentThemeIndex];

  int get currentThemeIndex =>
      _currentThemeIndex;

  bool get isDark =>
      currentTheme.isDark;

  // =========================
  // ALTERAR TEMA
  // =========================

  void setTheme(int index) {
    if (index < 0 ||
        index >= themes.length) {
      return;
    }

    _currentThemeIndex = index;

    notifyListeners();
  }

  // =========================
  // PRÓXIMO TEMA
  // =========================

  void nextTheme() {
    _currentThemeIndex++;

    if (_currentThemeIndex >=
        themes.length) {
      _currentThemeIndex = 0;
    }

    notifyListeners();
  }

  // =========================
  // TOGGLE DARK MODE
  // =========================

  void toggleDarkMode() {
    if (isDark) {
      final lightThemeIndex =
          themes.indexWhere(
            (theme) =>
                !theme.isDark,
          );

      if (lightThemeIndex != -1) {
        _currentThemeIndex =
            lightThemeIndex;
      }
    } else {
      final darkThemeIndex =
          themes.indexWhere(
            (theme) =>
                theme.isDark,
          );

      if (darkThemeIndex != -1) {
        _currentThemeIndex =
            darkThemeIndex;
      }
    }

    notifyListeners();
  }

  // =========================
  // MATERIAL THEME
  // =========================

  ThemeData get materialTheme {
    return ThemeData(
      useMaterial3: true,

      brightness:
          isDark
              ? Brightness.dark
              : Brightness.light,

      scaffoldBackgroundColor:
          currentTheme
              .backgroundColor,

      primaryColor:
          currentTheme
              .primaryColor,

      colorScheme: ColorScheme(
        brightness:
            isDark
                ? Brightness.dark
                : Brightness.light,

        primary:
            currentTheme
                .primaryColor,

        onPrimary:
            Colors.white,

        secondary:
            currentTheme
                .accentColor,

        onSecondary:
            Colors.white,

        error: Colors.red,

        onError: Colors.white,

        surface:
            currentTheme
                .surfaceColor,

        onSurface:
            currentTheme
                .textColor,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor:
            currentTheme
                .surfaceColor,

        foregroundColor:
            currentTheme.textColor,

        elevation: 0,
      ),

      cardColor:
          currentTheme.surfaceColor,

      dividerColor:
          currentTheme
              .secondaryTextColor
              .withValues(
                alpha: 0.2,
              ),

      textTheme: TextTheme(
        bodyLarge: TextStyle(
          color:
              currentTheme.textColor,
        ),

        bodyMedium: TextStyle(
          color:
              currentTheme.textColor,
        ),

        titleLarge: TextStyle(
          color:
              currentTheme.textColor,
        ),
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor:
            currentTheme
                .primaryColor,

        thumbColor:
            currentTheme
                .primaryColor,
      ),
    );
  }
}