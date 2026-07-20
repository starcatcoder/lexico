import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/history_item.dart';

class HistoryService {
  static const String _key = 'reading_history';

  /// Adiciona um item ao histórico
  static Future<void> add({
    required String id,
    required String title,
    required String documentType,
    required String preview,
    required DateTime date,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final history = await getHistory();

    history.removeWhere((item) => item.id == id);

    history.insert(
      0,
      HistoryItem(
        id: id,
        title: title,
        documentType: documentType,
        preview: preview,
        date: date,
      ),
    );

    final json = jsonEncode(
      history.map((e) => e.toMap()).toList(),
    );

    await prefs.setString(_key, json);
  }

  /// Obtém todo o histórico
  static Future<List<HistoryItem>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();

    final json = prefs.getString(_key);

    if (json == null || json.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(json);

    return decoded
        .map(
          (e) => HistoryItem.fromMap(
            Map<String, dynamic>.from(e),
          ),
        )
        .toList();
  }

  /// Remove todo o histórico
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  /// Remove um item específico
  static Future<void> remove(String id) async {
    final prefs = await SharedPreferences.getInstance();

    final history = await getHistory();

    history.removeWhere((e) => e.id == id);

    await prefs.setString(
      _key,
      jsonEncode(
        history.map((e) => e.toMap()).toList(),
      ),
    );
  }

  /// Verifica se já existe no histórico
  static Future<bool> contains(String id) async {
    final history = await getHistory();
    return history.any((e) => e.id == id);
  }
}