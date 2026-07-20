import 'dart:isolate';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:syncfusion_flutter_pdf/pdf.dart';

import '../core/document_engine/document_classifier.dart';
import '../models/document_type.dart';

// ======================================================
// MODELOS DE ESTRUTURAÇÃO DE LIVRO
// ======================================================

enum PdfBlockType {
  heading1, // Para títulos de capítulos (ex: I, V, X)
  heading2, // Para subítulos ou dedicatórias
  paragraph, // Texto corrido do livro
  quote, // Citações/falas de personagens
  illustration // Espaço para imagens/ilustrações originais
}

class PdfContentBlock {
  final PdfBlockType type;
  final String text;

  const PdfContentBlock({
    required this.type,
    required this.text,
  });

  Map<String, dynamic> toMap() => {
        'type': type.index,
        'text': text,
      };

  factory PdfContentBlock.fromMap(Map<String, dynamic> map) => PdfContentBlock(
        type: PdfBlockType.values[map['type'] as int],
        text: map['text'] as String,
      );
}

class PdfPageData {
  final int pageNumber;
  final String text;
  final List<PdfContentBlock> blocks;

  const PdfPageData({
    required this.pageNumber,
    required this.text,
    required this.blocks,
  });

  Map<String, dynamic> toMap() => {
        'pageNumber': pageNumber,
        'text': text,
        'blocks': blocks.map((b) => b.toMap()).toList(),
      };
  
  factory PdfPageData.fromMap(Map<String, dynamic> map) => PdfPageData(
        pageNumber: map['pageNumber'] as int,
        text: map['text'] as String,
        blocks: (map['blocks'] as List)
            .map((b) => PdfContentBlock.fromMap(b))
            .toList(),
      );
}

class PdfMetadata {
  final String? title;
  final String? author;
  final String? subject;

  const PdfMetadata({
    this.title,
    this.author,
    this.subject,
  });

  Map<String, dynamic> toMap() => {'title': title, 'author': author, 'subject': subject};
  
  factory PdfMetadata.fromMap(Map<String, dynamic> map) => PdfMetadata(
        title: map['title'] as String?,
        author: map['author'] as String?,
        subject: map['subject'] as String?,
      );
}

class PdfImportResult {
  final String text;
  final DocumentType type;
  final int pages;
  final int characters;
  final int words;
  final double readingTime;
  final String? fileName;
  final String? filePath;
  final List<PdfPageData> pageData;
  final List<String> bookmarks;
  final bool isScanned;
  final String language;
  final PdfMetadata metadata;

  const PdfImportResult({
    required this.text,
    required this.type,
    required this.pages,
    required this.characters,
    required this.words,
    required this.readingTime,
    required this.fileName,
    required this.filePath,
    required this.pageData,
    required this.bookmarks,
    required this.isScanned,
    required this.language,
    required this.metadata,
  });
}

// ======================================================
// PDF SERVICE
// ======================================================

class PdfService {
  static final RegExp _softHyphenRegEx = RegExp(r'(\w+)-\s*\n\s*(\w+)');
  static final RegExp _multiSpaceRegEx = RegExp(r'[ \t]{2,}');
  static final RegExp _wordSplitRegEx = RegExp(r'\s+');
  static final RegExp _chapterRegEx = RegExp(r'^(I|V|X|L|C|D|M){1,5}$', caseSensitive: true);

  // Regex para detectar lixo de extração de fontes sem CMap (PostScript / Hexadecimal)
  static final RegExp _postScriptArtifactRegEx = RegExp(r'\[\s*\(.*?\)\s*[-\d\.\s\w\\\/]+\]');
  static final RegExp _hexStreamArtifactRegEx = RegExp(r'<[0-9a-fA-F\s]{16,}>');

  Future<PdfImportResult?> pickAndExtractText({
    Function(double)? onProgress,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );

    if (result == null || result.files.single.bytes == null) {
      return null;
    }

    final file = result.files.single;

    return extractFromBytes(
      file.bytes!,
      fileName: file.name,
      filePath: file.path,
      onProgress: onProgress,
    );
  }

  Future<PdfImportResult?> downloadAndExtractText(
    String url, {
    String? fileName,
    Function(double)? onProgress,
  }) async {
    try {
      onProgress?.call(0.1);
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode != 200) {
        throw Exception("Falha ao baixar o arquivo. Status: ${response.statusCode}");
      }

      onProgress?.call(0.3);

      return await extractFromBytes(
        response.bodyBytes,
        fileName: fileName ?? url.split('/').last,
        onProgress: (p) => onProgress?.call(0.3 + (p * 0.7)),
      );
    } catch (e) {
      throw Exception("Erro ao baixar e processar o PDF: $e");
    }
  }

  Future<PdfImportResult> extractFromBytes(
    Uint8List bytes, {
    String? fileName,
    String? filePath,
    Function(double)? onProgress,
  }) async {
    try {
      Map<String, dynamic> isolateResult;

      if (kIsWeb) {
        isolateResult = await _processPdfInWebChunks(bytes, onProgress);
      } else {
        isolateResult = await Isolate.run(() {
          return _processPdfInBackground(bytes);
        });
      }

      final pageData = (isolateResult['pageData'] as List)
          .map((e) => PdfPageData.fromMap(e))
          .toList();

      final bookmarks = List<String>.from(isolateResult['bookmarks'] ?? []);
      final metadata = PdfMetadata.fromMap(isolateResult['metadata']);
      final text = isolateResult['text'] as String;
      final pageCount = isolateResult['pageCount'] as int;
      final words = isolateResult['words'] as int;
      final emptyPages = isolateResult['emptyPages'] as int;

      final scanned = _detectScannedPdf(
        text: text,
        pages: pageCount,
        emptyPages: emptyPages,
        words: words,
      );

      final language = _detectLanguage(text);
      onProgress?.call(1.0);

      return PdfImportResult(
        text: text,
        type: DocumentClassifier.classify(text),
        pages: pageCount,
        characters: text.length,
        words: words,
        readingTime: words / 160,
        fileName: fileName,
        filePath: filePath,
        pageData: pageData,
        bookmarks: bookmarks,
        isScanned: scanned,
        language: language,
        metadata: metadata,
      );
    } catch (e) {
      throw Exception("Não foi possível ler o PDF: $e");
    }
  }

  Future<Map<String, dynamic>> _processPdfInWebChunks(
    Uint8List bytes,
    Function(double)? onProgress,
  ) async {
    PdfDocument? document;
    try {
      document = PdfDocument(inputBytes: bytes);
      final info = document.documentInformation;

      final metadataMap = {
        'title': _safe(info.title),
        'author': _safe(info.author),
        'subject': _safe(info.subject),
      };

      final bookmarksList = <String>[];
      void extractBookmarks(var collection) {
        for (int i = 0; i < collection.count; i++) {
          final bm = collection[i];
          if (bm.title.isNotEmpty) bookmarksList.add(bm.title);
          if (bm.childBookmarks.count > 0) extractBookmarks(bm.childBookmarks);
        }
      }
      extractBookmarks(document.bookmarks);

      final extractor = PdfTextExtractor(document);
      final pageCount = document.pages.count;

      final pageDataList = <Map<String, dynamic>>[];
      final buffer = StringBuffer();
      int emptyPages = 0;

      for (int page = 0; page < pageCount; page++) {
        String extracted;
        try {
          extracted = extractor.extractText(startPageIndex: page, endPageIndex: page);
        } catch (_) {
          extracted = '';
        }

        extracted = _cleanPdfTextStatic(extracted);

        if (extracted.trim().isEmpty) {
          emptyPages++;
        }

        final blocks = _parsePageIntoBlocks(extracted);

        pageDataList.add({
          'pageNumber': page + 1,
          'text': extracted,
          'blocks': blocks.map((b) => b.toMap()).toList(),
        });

        buffer.writeln("\n\n--- PÁGINA ${page + 1} ---\n");
        if (extracted.isNotEmpty) buffer.writeln(extracted);

        if (page % 10 == 0 && pageCount > 0) {
          onProgress?.call(0.3 + (0.6 * (page / pageCount)));
          await Future.delayed(Duration.zero);
        }
      }

      final text = _cleanPdfTextStatic(buffer.toString());
      final words = _countWordsStatic(text);

      return {
        'text': text,
        'pageCount': pageCount,
        'words': words,
        'emptyPages': emptyPages,
        'pageData': pageDataList,
        'bookmarks': bookmarksList,
        'metadata': metadataMap,
      };
    } finally {
      document?.dispose();
    }
  }

  static Map<String, dynamic> _processPdfInBackground(Uint8List bytes) {
    PdfDocument? document;
    try {
      document = PdfDocument(inputBytes: bytes);
      final info = document.documentInformation;

      final metadataMap = {
        'title': _safe(info.title),
        'author': _safe(info.author),
        'subject': _safe(info.subject),
      };

      final bookmarksList = <String>[];
      void extractBookmarks(var collection) {
        for (int i = 0; i < collection.count; i++) {
          final bm = collection[i];
          if (bm.title.isNotEmpty) bookmarksList.add(bm.title);
          if (bm.childBookmarks.count > 0) extractBookmarks(bm.childBookmarks);
        }
      }
      extractBookmarks(document.bookmarks);

      final extractor = PdfTextExtractor(document);
      final pageCount = document.pages.count;

      final pageDataList = <Map<String, dynamic>>[];
      final buffer = StringBuffer();
      int emptyPages = 0;

      for (int page = 0; page < pageCount; page++) {
        String extracted;
        try {
          extracted = extractor.extractText(startPageIndex: page, endPageIndex: page);
        } catch (_) {
          extracted = '';
        }

        extracted = _cleanPdfTextStatic(extracted);

        if (extracted.trim().isEmpty) emptyPages++;

        final blocks = _parsePageIntoBlocks(extracted);

        pageDataList.add({
          'pageNumber': page + 1,
          'text': extracted,
          'blocks': blocks.map((b) => b.toMap()).toList(),
        });

        buffer.writeln("\n\n--- PÁGINA ${page + 1} ---\n");
        if (extracted.isNotEmpty) buffer.writeln(extracted);
      }

      final text = _cleanPdfTextStatic(buffer.toString());
      final words = _countWordsStatic(text);

      return {
        'text': text,
        'pageCount': pageCount,
        'words': words,
        'emptyPages': emptyPages,
        'pageData': pageDataList,
        'bookmarks': bookmarksList,
        'metadata': metadataMap,
      };
    } finally {
      document?.dispose();
    }
  }

  static List<PdfContentBlock> _parsePageIntoBlocks(String pageText) {
    if (pageText.trim().isEmpty) return [];

    if (pageText.contains('[Texto codificado / fonte protegida]')) {
      return [
        const PdfContentBlock(
          type: PdfBlockType.paragraph,
          text: '[Esta página contém fontes protegidas ou sem mapeamento de texto nativo]',
        )
      ];
    }

    final lines = pageText.split('\n');
    final blocks = <PdfContentBlock>[];
    final paragraphBuffer = StringBuffer();

    void flushParagraph() {
      if (paragraphBuffer.isNotEmpty) {
        blocks.add(PdfContentBlock(
          type: PdfBlockType.paragraph,
          text: paragraphBuffer.toString().trim(),
        ));
        paragraphBuffer.clear();
      }
    }

    for (var line in lines) {
      final trimmed = line.trim();

      if (trimmed.isEmpty) {
        flushParagraph();
        continue;
      }

      if (_chapterRegEx.hasMatch(trimmed) && trimmed.length <= 4) {
        flushParagraph();
        blocks.add(PdfContentBlock(type: PdfBlockType.heading1, text: trimmed));
        continue;
      }

      if (trimmed.startsWith("Para ") || (trimmed.length < 30 && !trimmed.contains('.'))) {
        flushParagraph();
        blocks.add(PdfContentBlock(type: PdfBlockType.heading2, text: trimmed));
        continue;
      }

      if (trimmed.startsWith('"') || trimmed.startsWith('—') || trimmed.startsWith('«')) {
        flushParagraph();
        blocks.add(PdfContentBlock(type: PdfBlockType.quote, text: trimmed));
        continue;
      }

      if (paragraphBuffer.isNotEmpty) {
        paragraphBuffer.write(' ');
      }
      paragraphBuffer.write(trimmed);
    }

    flushParagraph();
    return blocks;
  }

  static String _cleanPdfTextStatic(String text) {
    if (text.isEmpty) return '';

    String cleaned = text;
    if (_postScriptArtifactRegEx.hasMatch(cleaned) || _hexStreamArtifactRegEx.hasMatch(cleaned)) {
      cleaned = cleaned.replaceAll(_postScriptArtifactRegEx, '');
      cleaned = cleaned.replaceAll(_hexStreamArtifactRegEx, '');
      if (cleaned.trim().isEmpty) {
        return '[Texto codificado / fonte protegida]';
      }
    }

    cleaned = cleaned
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll('\u00AD', '')
        .replaceAll('\u00A0', ' ')
        .replaceAll('\u200B', '')
        .replaceAll('\t', ' ');

    cleaned = cleaned
        .replaceAll('“', '"')
        .replaceAll('”', '"')
        .replaceAll('‘', "'")
        .replaceAll('’', "'");

    // Correção para artefatos comuns de exportação editorial (ex: "IUma" -> "Uma")
    cleaned = cleaned.replaceAll(RegExp(r'\bIUma\b'), 'Uma');

    // Remove hifenizações indesejadas de quebras de linha em livros
    cleaned = cleaned.replaceAll(_softHyphenRegEx, r'$1$2');

    return cleaned.replaceAll(_multiSpaceRegEx, ' ').trim();
  }

  static int _countWordsStatic(String text) {
    return text.split(_wordSplitRegEx).where((e) => e.trim().isNotEmpty).length;
  }

  static String? _safe(String? value) {
    if (value == null) return null;
    final clean = value.trim();
    return clean.isEmpty ? null : clean;
  }

  bool _detectScannedPdf({required String text, required int pages, required int emptyPages, required int words}) {
    if (text.trim().isEmpty || (pages <= 3 && words < 20)) return true;
    if (pages > 0 && (emptyPages / pages) > 0.7) return true;
    return false;
  }

  String _detectLanguage(String text) {
    final lower = text.toLowerCase();
    int pt = 0, en = 0;
    for (final word in ['que', 'para', 'com', 'não', 'uma']) {
      if (lower.contains(' $word ')) pt++;
    }
    for (final word in ['the', 'and', 'with', 'from', 'this']) {
      if (lower.contains(' $word ')) en++;
    }
    return en > pt ? 'en' : 'pt-BR';
  }
}