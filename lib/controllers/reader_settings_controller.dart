import 'dart:async';
import 'package:flutter/material.dart';
import '../models/reader_settings.dart';
import '../services/storage_service.dart';

enum ReaderThemePreset { midnightBlue, oledBlack, forestFocus }

extension ReaderThemePresetX on ReaderThemePreset {
  String get value {
    switch (this) {
      case ReaderThemePreset.oledBlack: return "oledBlack";
      case ReaderThemePreset.forestFocus: return "forestFocus";
      case ReaderThemePreset.midnightBlue: return "midnightBlue";
    }
  }
}

class ReaderSettingsController extends ChangeNotifier {
  ReaderSettings _settings = ReaderSettings.defaultSettings();
  ReaderThemePreset _preset = ReaderThemePreset.midnightBlue;
  Timer? _saveTimer;

  ReaderSettings get settings => _settings;
  ReaderThemePreset get preset => _preset;

  ReaderSettingsController() {
    loadSettings();
  }

  // ======================================================
  // CARREGAR
  // ======================================================
  Future<void> loadSettings() async {
    try {
      _settings = await StorageService.loadReaderSettings();
      _preset = _convertPreset(_settings.themePreset);
    } catch (e) {
      _settings = ReaderSettings.defaultSettings();
      _preset = ReaderThemePreset.midnightBlue;
    }
    notifyListeners();
  }

  // ======================================================
  // PERFIS
  // ======================================================
  Future<void> applyProfile(ReadingProfile profile) async {
    switch (profile) {
      case ReadingProfile.standard: await applyStandardProfile(); break;
      case ReadingProfile.adhd: await applyAdhdProfile(); break;
      case ReadingProfile.dyslexia: await applyDyslexiaProfile(); break;
      case ReadingProfile.lowVision: await applyLowVisionProfile(); break;
    }
  }

  Future<void> applyStandardProfile() async {
    _settings = _settings.copyWith(
      profile: ReadingProfile.standard,
      fontSize: 18,
      lineHeight: 1.6,
      letterSpacing: 0.2,
      paragraphSpacing: 18,
      bionicIntensity: 0.35,
      focusMode: false,
      rulerEnabled: false,
      fontFamily: "Lexend",
    );
    _update();
  }

  Future<void> applyAdhdProfile() async {
    _settings = _settings.copyWith(
      profile: ReadingProfile.adhd,
      fontSize: 22,
      lineHeight: 1.9,
      letterSpacing: 0.5,
      paragraphSpacing: 26,
      bionicIntensity: 0.50,
      focusMode: true,
      rulerEnabled: true,
      rulerHeight: 90,
      rulerOpacity: 0.25,
      contentWidth: 700,
    );
    _update();
  }

  Future<void> applyDyslexiaProfile() async {
    _settings = _settings.copyWith(
      profile: ReadingProfile.dyslexia,
      fontSize: 20,
      lineHeight: 2.0,
      letterSpacing: 0.8,
      paragraphSpacing: 30,
      bionicIntensity: 0.65,
      focusMode: true,
      rulerEnabled: true,
      rulerHeight: 100,
      rulerOpacity: 0.20,
      fontFamily: "Lexend",
    );
    _update();
  }

  Future<void> applyLowVisionProfile() async {
    _settings = _settings.copyWith(
      profile: ReadingProfile.lowVision,
      fontSize: 28,
      lineHeight: 2.3,
      letterSpacing: 1.0,
      contentWidth: 1100,
      focusMode: true,
    );
    _update();
  }

  // ======================================================
  // AJUSTES MANUAIS
  // ======================================================
  Future<void> setFontSize(double value) async {
    _settings = _settings.copyWith(fontSize: value.clamp(14, 50));
    _update();
  }

  Future<void> setLineHeight(double value) async {
    _settings = _settings.copyWith(lineHeight: value.clamp(1, 3));
    _update();
  }

  Future<void> setLetterSpacing(double value) async {
    _settings = _settings.copyWith(letterSpacing: value);
    _update();
  }

  Future<void> setParagraphSpacing(double value) async {
    _settings = _settings.copyWith(paragraphSpacing: value.clamp(0, 80));
    _update();
  }

  Future<void> setBionicIntensity(double value) async {
    _settings = _settings.copyWith(bionicIntensity: value.clamp(0, 1));
    _update();
  }

  Future<void> setContentWidth(double value) async {
    _settings = _settings.copyWith(contentWidth: value.clamp(400, 1200));
    _update();
  }

  Future<void> setFontFamily(String value) async {
    _settings = _settings.copyWith(fontFamily: value);
    _update();
  }

  Future<void> setRulerHeight(double value) async {
    _settings = _settings.copyWith(rulerHeight: value.clamp(40, 180));
    _update();
  }

  Future<void> setRulerOpacity(double value) async {
    _settings = _settings.copyWith(rulerOpacity: value.clamp(0.05, 0.8));
    _update();
  }

  Future<void> setSpeechRate(double value) async {
    _settings = _settings.copyWith(speechRate: value.clamp(0.2, 2.0));
    _update();
  }

  Future<void> setSpeechPitch(double value) async {
    _settings = _settings.copyWith(speechPitch: value.clamp(0.5, 2.0));
    _update();
  }

  Future<void> setSpeechVolume(double value) async {
    _settings = _settings.copyWith(speechVolume: value.clamp(0.0, 1.0));
    _update();
  }

  // ======================================================
  // TEMA
  // ======================================================
  Future<void> setPreset(ReaderThemePreset value) async {
    _preset = value;
    _settings = _settings.copyWith(
      themePreset: value.value,
      darkMode: value != ReaderThemePreset.midnightBlue,
    );
    _update();
  }

  Future<void> toggleDarkMode() async {
    _settings = _settings.copyWith(darkMode: !_settings.darkMode);
    _update();
  }

  // Novo método adicionado
  Future<void> toggleNightReadingMode() async {
    _settings = _settings.copyWith(
      nightReadingMode: !_settings.nightReadingMode,
    );
    _update();
  }

  Future<void> toggleRuler() async {
    _settings = _settings.copyWith(rulerEnabled: !_settings.rulerEnabled);
    _update();
  }

  Future<void> toggleFocusMode() async {
    _settings = _settings.copyWith(focusMode: !_settings.focusMode);
    _update();
  }

  void _update() {
    notifyListeners();
    _saveDebounced();
  }

  void _saveDebounced() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      StorageService.saveReaderSettings(_settings);
    });
  }

  ReaderThemePreset _convertPreset(String value) {
    return ReaderThemePreset.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ReaderThemePreset.midnightBlue,
    );
  }

  Future<void> resetSettings() async {
    _settings = ReaderSettings.defaultSettings();
    _preset = ReaderThemePreset.midnightBlue;
    _update();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }
}