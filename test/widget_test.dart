class StudyEngine {
  /// 📌 Divide texto em frases (mais robusto)
  static List<String> splitIntoLines(String text) {
    return text
        .split(RegExp(r'[.!?]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  /// 📌 Resumo básico (primeiras frases relevantes)
  static String generateSummary(String text) {
    final sentences = splitIntoLines(text);

    if (sentences.isEmpty) {
      return "📌 Resumo indisponível";
    }

    final summary = sentences.take(2).join('. ');

    return "📌 Resumo:\n$summary.";
  }

  /// 📌 Extrai palavras-chave
  static List<String> extractKeywords(String text) {
    final words = text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sáàâãéêíóôõúç]'), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 4)
        .toList();

    return words.toSet().take(10).toList();
  }

  /// 📌 Complexidade simples do texto
  static double calculateComplexity(String text) {
    final sentences = splitIntoLines(text);
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

    if (sentences.isEmpty) return 0;

    final avg = words / sentences.length;

    return double.parse(avg.toStringAsFixed(2));
  }
}