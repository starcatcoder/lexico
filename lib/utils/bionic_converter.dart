class BionicWord {
  final String bold;
  final String normal;
  const BionicWord({required this.bold, required this.normal});
}

class BionicConverter {
  static List<BionicWord> convert(String text, {double intensity = 0.45}) {
    if (text.isEmpty) return [];
    final words = text.split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    return words.map((word) {
      final match = RegExp(r'^([a-zA-ZÀ-ÿ0-9]+)(.*)$').firstMatch(word);
      if (match == null) return BionicWord(bold: word, normal: '');
      final base = match.group(1) ?? '';
      final suffix = match.group(2) ?? '';
      if (base.length <= 2) return BionicWord(bold: base, normal: suffix);
      int split = (base.length * intensity).round().clamp(1, base.length - 1);
      return BionicWord(bold: base.substring(0, split), normal: base.substring(split) + suffix);
    }).toList();
  }
}