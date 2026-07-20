class TextCleaner {
  /// Limpeza de segurança máxima: Remove tudo que não for um caractere UTF-16 válido.
  static String _ensureValidUtf16(String text) {
    // Esta regex remove qualquer coisa que não esteja na faixa básica do Unicode,
    // que é a causa comum do erro de "well-formed UTF-16" no Flutter.
    return text.replaceAll(RegExp(r'[^\u0000-\uFFFF]'), '');
  }

  static String normalize(String text) {
    if (text.isEmpty) return '';
    String sanitized = _ensureValidUtf16(text);
    return sanitized
        .replaceAll(RegExp(r'[\r\n\t\u200B-\u200D\uFEFF]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String normalizeSmart(String text) {
    if (text.isEmpty) return '';
    
    // Aplica a proteção logo na entrada
    String cleaned = _ensureValidUtf16(text)
        .replaceAll(RegExp(r'[\r\n\t\u200B-\u200D\uFEFF]'), ' ')
        .replaceAll(RegExp(r'(\w+)-\s+(\w+)'), r'$1$2')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return cleaned;
  }

  static String normalizeHeavy(String text) {
    if (text.isEmpty) return '';

    // Aqui filtramos ainda mais agressivamente
    return _ensureValidUtf16(text)
        .replaceAll(RegExp(r'[^\w\sÀ-ÿ.,!?;:()\-/%$]'), ' ') 
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String sanitizeForTTS(String text) {
    // Remove qualquer coisa fora do padrão ASCII + Latino básico
    return _ensureValidUtf16(text)
        .replaceAll(RegExp(r'[^\x00-\x7F\u00C0-\u00FF]+'), ' ') 
        .trim();
  }
}