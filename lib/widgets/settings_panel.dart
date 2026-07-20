import 'package:flutter/material.dart';
import 'font_selector.dart';
import 'theme_selector.dart';

class SettingsPanel extends StatelessWidget {
  final double fontSize;
  final double lineHeight;
  final double intensity;
  final double letterSpacing;
  final double paragraphSpacing;
  final String currentFont;

  final Function(double) onFontSizeChanged;
  final Function(double) onLineHeightChanged;
  final Function(double) onIntensityChanged;
  final Function(double) onLetterSpacingChanged;
  final Function(double) onParagraphSpacingChanged;
  final Function(String) onFontChanged;

  const SettingsPanel({
    super.key,
    required this.fontSize,
    required this.lineHeight,
    required this.intensity,
    required this.letterSpacing,
    required this.paragraphSpacing,
    required this.currentFont,
    required this.onFontSizeChanged,
    required this.onLineHeightChanged,
    required this.onIntensityChanged,
    required this.onLetterSpacingChanged,
    required this.onParagraphSpacingChanged,
    required this.onFontChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        sliderTheme: SliderThemeData(
          activeTrackColor: Colors.white,
          inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
          thumbColor: Colors.white,
          overlayColor: Colors.white.withValues(alpha: 0.2),
        ),
      ),
      child: Container(
        width: 380,
        constraints: const BoxConstraints(maxHeight: 800),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFF1B202B),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.30),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Scrollbar(
          thumbVisibility: true,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 28),
                _slider(title: 'Tamanho da Fonte', icon: Icons.format_size_rounded, value: fontSize, min: 16, max: 42, onChanged: onFontSizeChanged),
                _slider(title: 'Altura da Linha', icon: Icons.format_line_spacing_rounded, value: lineHeight, min: 1.0, max: 3.0, onChanged: onLineHeightChanged),
                _slider(title: 'Intensidade Bionic', icon: Icons.visibility_rounded, value: intensity, min: 0.2, max: 1.0, onChanged: onIntensityChanged),
                _slider(title: 'Espaçamento entre Letras', icon: Icons.space_bar_rounded, value: letterSpacing, min: 0, max: 5, onChanged: onLetterSpacingChanged),
                _slider(title: 'Espaçamento entre Parágrafos', icon: Icons.subject_rounded, value: paragraphSpacing, min: 0, max: 60, onChanged: onParagraphSpacingChanged),
                const SizedBox(height: 30),
                _sectionTitle(icon: Icons.palette_outlined, title: 'Temas'),
                const SizedBox(height: 14),
                const ThemeSelector(),
                const SizedBox(height: 30),
                _sectionTitle(icon: Icons.font_download_rounded, title: 'Fontes'),
                const SizedBox(height: 14),
                FontSelector(currentFont: currentFont, onChanged: onFontChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() => Row(
    children: [
      const Icon(Icons.tune_rounded, color: Colors.white),
      const SizedBox(width: 10),
      const Text('Configurações', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
      const Spacer(),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(30)),
        child: const Text('Focus Ready', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
      ),
    ],
  );

  Widget _sectionTitle({required IconData icon, required String title}) => Row(
    children: [
      Icon(icon, color: Colors.white70, size: 18),
      const SizedBox(width: 8),
      Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
    ],
  );

  Widget _slider({
    required String title,
    required IconData icon,
    required double value,
    required double min,
    required double max,
    required Function(double) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white70, size: 18),
                const SizedBox(width: 10),
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(30)),
                  child: Text(value.toStringAsFixed(1), style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            Slider(value: value, min: min, max: max, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}