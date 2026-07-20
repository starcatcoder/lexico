import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/progress/reading_progress.dart';

class ProgressController extends ChangeNotifier {
  static const String boxName = 'reading_progress';

  Box<ReadingProgress>? _box;

  bool _initialized = false;

  bool get initialized => _initialized;

  Future<void> init() async {
    if (_initialized) return;

    _box = await Hive.openBox<ReadingProgress>(
      boxName,
    );

    _initialized = true;

    notifyListeners();
  }

  // ==========================
  // DOCUMENTOS RECENTES
  // ==========================

  List<ReadingProgress> get recentDocuments {
    if (_box == null) return [];

    final docs = _box!.values.toList();

    docs.sort(
      (a, b) =>
          b.lastRead.compareTo(
        a.lastRead,
      ),
    );

    return docs;
  }

  // ==========================
  // SALVAR PROGRESSO
  // ==========================

  Future<void> saveProgress({
    required String documentId,
    required String title,
    required int paragraphIndex,
    required int wordIndex,
    required double scrollOffset,
    required double progress,
    required int readingTimeSeconds,
  }) async {
    if (_box == null) {
      await init();
    }

    final item = ReadingProgress(
      documentId: documentId,
      documentTitle: title,
      paragraphIndex: paragraphIndex,
      wordIndex: wordIndex,
      scrollOffset: scrollOffset,
      progress: progress,
      lastRead: DateTime.now(),
      readingTimeSeconds:
          readingTimeSeconds,
    );

    await _box!.put(
      documentId,
      item,
    );

    notifyListeners();
  }

  // ==========================
  // CARREGAR PROGRESSO
  // ==========================

  ReadingProgress? getProgress(
    String documentId,
  ) {
    if (_box == null) return null;

    return _box!.get(
      documentId,
    );
  }

  bool hasProgress(
    String documentId,
  ) {
    if (_box == null) return false;

    return _box!.containsKey(
      documentId,
    );
  }

  // ==========================
  // REMOVER
  // ==========================

  Future<void> deleteProgress(
    String documentId,
  ) async {
    if (_box == null) return;

    await _box!.delete(
      documentId,
    );

    notifyListeners();
  }

  // ==========================
  // LIMPAR TUDO
  // ==========================

  Future<void> clearAll() async {
    if (_box == null) return;

    await _box!.clear();

    notifyListeners();
  }

  // ==========================
  // ESTATÍSTICAS
  // ==========================

  int get totalDocumentsRead {
    if (_box == null) return 0;

    return _box!.length;
  }

  int get totalReadingTimeSeconds {
    if (_box == null) return 0;

    return _box!.values.fold(
      0,
      (
        total,
        item,
      ) =>
          total +
          item.readingTimeSeconds,
    );
  }

  double get totalReadingHours {
    return totalReadingTimeSeconds /
        3600;
  }

  int get totalReadingMinutes {
    return totalReadingTimeSeconds ~/
        60;
  }

  double get averageProgress {
    if (_box == null ||
        _box!.isEmpty) {
      return 0;
    }

    final sum = _box!.values.fold(
      0.0,
      (
        total,
        item,
      ) =>
          total + item.progress,
    );

    return sum / _box!.length;
  }

  int get completedDocuments {
    if (_box == null) return 0;

    return _box!.values
        .where(
          (e) => e.progress >= 0.95,
        )
        .length;
  }

  // ==========================
  // ÚLTIMO DOCUMENTO
  // ==========================

  ReadingProgress? get lastOpenedDocument {
    if (_box == null ||
        _box!.isEmpty) {
      return null;
    }

    final docs = recentDocuments;

    return docs.first;
  }

  // ==========================
  // RESUMIR LEITURA
  // ==========================

  ReadingProgress? resumeDocument(
    String documentId,
  ) {
    return getProgress(
      documentId,
    );
  }
}