import 'dart:io';
import 'dart:typed_data';

import 'ocr_engine.dart';
import 'ocr_models.dart';
import 'ocr_progress.dart';

class OCRService {
  final OCREngine engine;

  OCRService({
    OCREngine? engine,
  }) : engine = engine ?? OCREngine();

  // ============================================================
  // EXTRAIR TEXTO (Compatível com DocumentController)
  // ============================================================

  Future<String> extractText(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return "";
      }
      final bytes = await file.readAsBytes();
      final result = await processImage(bytes: bytes);
      return result.success ? result.text : "";
    } catch (e) {
      return "";
    }
  }

  // ============================================================
  // PROCESSAR IMAGEM
  // ============================================================

  Future<OCRResult> processImage({
    required Uint8List bytes,
    String? documentId,
    OCRProgress? progress,
  }) async {
    try {
      if (bytes.isEmpty) {
        return _errorResult(
          "Imagem vazia",
        );
      }

      if (bytes.length < 100) {
        return _errorResult(
          "Imagem inválida ou corrompida",
        );
      }

      final result = await engine.processImage(
        imageBytes: bytes,
        documentId: documentId,
        progress: progress,
      );

      return result;
    } catch (e) {
      return _errorResult(
        "Erro no serviço OCR: $e",
      );
    }
  }

  // ============================================================
  // DETECTAR NECESSIDADE DE OCR
  // ============================================================

  bool needsOCR(
    String extractedText,
  ) {
    final text = extractedText.trim();

    if (text.isEmpty) {
      return true;
    }

    if (text.length < 50) {
      return true;
    }

    final words = text
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .length;

    if (words < 10) {
      return true;
    }

    final letters = RegExp(r'[a-zA-ZÀ-ÿ]')
        .allMatches(text)
        .length;

    final ratio =
        text.isEmpty ? 0 : letters / text.length;

    if (ratio < 0.40) {
      return true;
    }

    return false;
  }

  // ============================================================
  // QUALIDADE DO TEXTO
  // ============================================================

  bool hasReadableText(
    OCRResult result,
  ) {
    if (!result.success) {
      return false;
    }

    final text = result.text.trim();

    if (text.length < 10) {
      return false;
    }

    if (result.confidence < 0.30) {
      return false;
    }

    return true;
  }

  // ============================================================
  // SCORE DE QUALIDADE
  // ============================================================

  double qualityScore(
    OCRResult result,
  ) {
    if (!result.success) {
      return 0;
    }

    final confidence =
        result.confidence.clamp(0.0, 1.0);

    final sizeScore =
        (result.text.length / 1000)
            .clamp(0.0, 1.0);

    return ((confidence * 0.7) +
            (sizeScore * 0.3))
        .clamp(0.0, 1.0);
  }

  // ============================================================
  // ESTATÍSTICAS
  // ============================================================

  Map<String, dynamic> getStatistics(
    OCRResult result,
  ) {
    return {
      "success": result.success,
      "characters":
          result.statistics.characters,
      "words":
          result.statistics.words,
      "pages":
          result.statistics.processedPages,
      "confidence":
          result.confidence,
      "quality":
          qualityScore(result),
      "processingTime":
          result.processingTime
              .inMilliseconds,
      "usedCache":
          result.usedCache,
      "usedOCR":
          result.usedOCR,
      "warnings":
          result.warnings.length,
    };
  }

  // ============================================================
  // PDF ESCANEADO
  // ============================================================

  Future<OCRResult> processPdfPage({
    required Uint8List pageBytes,
    required int pageNumber,
    String? documentId,
    OCRProgress? progress,
  }) async {
    return processImage(
      bytes: pageBytes,
      documentId: documentId == null
          ? null
          : "${documentId}_page_$pageNumber",
      progress: progress,
    );
  }

  // ============================================================
  // AUXILIAR
  // ============================================================

  OCRResult _errorResult(
    String message,
  ) {
    return OCRResult(
      success: false,
      text: "",
      confidence: 0,
      usedOCR: false,
      usedCache: false,
      wasPreProcessed: false,
      pageCount: 0,
      processingTime: Duration.zero,
      warnings: [message],
      statistics: OCRStatistics.empty(),
    );
  }
}