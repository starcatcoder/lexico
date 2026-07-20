import '../../models/document_type.dart';

class DocumentClassifier {
  static DocumentType classify(String text) {
    final lower = text.toLowerCase();

    final lines = text.split('\n');

    final avgLineLength = lines.isEmpty
        ? 0
        : lines.map((e) => e.length).reduce((a, b) => a + b) ~/ lines.length;

    // =====================
    // TABELAS
    // =====================

    if (lower.contains('|') ||
        lower.contains('\t') ||
        RegExp(
          r'\d+\s+\d+\s+\d+',
        ).hasMatch(text)) {
      return DocumentType.table;
    }

    // =====================
    // ACADÊMICO
    // =====================

    if (lower.contains('referências') ||
        lower.contains('abstract') ||
        lower.contains('keywords') ||
        lower.contains('bibliografia') ||
        lower.contains('metodologia') ||
        lower.contains('introdução') ||
        lower.contains('conclusão')) {
      return DocumentType.academic;
    }

    // =====================
    // LIVRO
    // =====================

    if (lower.contains('capítulo') ||
        lower.contains('chapter') ||
        lower.contains('prólogo') ||
        lower.contains('epílogo') ||
        avgLineLength > 80) {
      return DocumentType.book;
    }

    // =====================
    // DOCUMENTO
    // =====================

    if (lower.contains('atenciosamente') ||
        lower.contains('assinatura') ||
        lower.contains('declaro') ||
        lower.contains('documento') ||
        lower.contains('cpf') ||
        lower.contains('rg')) {
      return DocumentType.document;
    }

    return DocumentType.unknown;
  }
}
