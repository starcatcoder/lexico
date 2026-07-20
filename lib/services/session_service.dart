import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ReadingSessionData {
  final String text;

  final int currentIndex;

  final double scrollOffset;

  final DateTime updatedAt;

  ReadingSessionData({
    required this.text,
    required this.currentIndex,
    required this.scrollOffset,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'currentIndex':
          currentIndex,
      'scrollOffset':
          scrollOffset,
      'updatedAt':
          updatedAt
              .toIso8601String(),
    };
  }

  factory ReadingSessionData.fromMap(
    Map<String, dynamic> map,
  ) {
    return ReadingSessionData(
      text: map['text'] ?? '',

      currentIndex:
          map['currentIndex'] ?? 0,

      scrollOffset:
          (map['scrollOffset'] ?? 0)
              .toDouble(),

      updatedAt:
          DateTime.tryParse(
            map['updatedAt'] ?? '',
          ) ??
          DateTime.now(),
    );
  }
}

class SessionSaveService {
  static const String
  _sessionKey =
      'focus_ready_reading_session';

  // =========================
  // SALVAR SESSÃO
  // =========================

  static Future<void> saveSession({
    required String text,
    required int currentIndex,
    required double scrollOffset,
  }) async {
    final prefs =
        await SharedPreferences.getInstance();

    final session =
        ReadingSessionData(
          text: text,
          currentIndex:
              currentIndex,
          scrollOffset:
              scrollOffset,
          updatedAt:
              DateTime.now(),
        );

    await prefs.setString(
      _sessionKey,
      jsonEncode(
        session.toMap(),
      ),
    );
  }

  // =========================
  // OBTER SESSÃO
  // =========================

  static Future<ReadingSessionData?>
  getSession() async {
    final prefs =
        await SharedPreferences.getInstance();

    final raw =
        prefs.getString(
          _sessionKey,
        );

    if (raw == null) {
      return null;
    }

    try {
      final decoded =
          jsonDecode(raw);

      return ReadingSessionData.fromMap(
        decoded,
      );
    } catch (_) {
      return null;
    }
  }

  // =========================
  // EXISTE SESSÃO
  // =========================

  static Future<bool>
  hasSession() async {
    final prefs =
        await SharedPreferences.getInstance();

    return prefs.containsKey(
      _sessionKey,
    );
  }

  // =========================
  // LIMPAR SESSÃO
  // =========================

  static Future<void>
  clearSession() async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.remove(
      _sessionKey,
    );
  }

  // =========================
  // RESTAURAR POSIÇÃO
  // =========================

  static Future<int>
  getSavedIndex() async {
    final session =
        await getSession();

    return session?.currentIndex ??
        0;
  }

  static Future<double>
  getSavedScrollOffset() async {
    final session =
        await getSession();

    return session?.scrollOffset ??
        0;
  }

  // =========================
  // TEXTO SALVO
  // =========================

  static Future<String?>
  getSavedText() async {
    final session =
        await getSession();

    return session?.text;
  }
}