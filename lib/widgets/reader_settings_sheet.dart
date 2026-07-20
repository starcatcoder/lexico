import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/reader_settings_controller.dart';
import '../models/reader_settings.dart';
import 'font_selector.dart';
import 'theme_selector.dart';

class ReaderSettingsSheet extends StatelessWidget {
  const ReaderSettingsSheet({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ReaderSettingsController>();
    final settings = controller.settings;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  // Correção aplicada aqui para evitar depreciação
                  color: const Color(0xFF6D5DFB).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      color: Color(0xFF6D5DFB),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        settings.profile == ReadingProfile.adhd
                            ? "Perfil TDAH ativo: foco aumentado, régua habilitada e espaçamento otimizado."
                            : settings.profile == ReadingProfile.dyslexia
                                ? "Perfil Dislexia ativo: leitura biônica e espaçamento ampliado."
                                : settings.profile == ReadingProfile.lowVision
                                    ? "Perfil Baixa Visão ativo: fonte ampliada e contraste reforçado."
                                    : "Perfil padrão ativo.",
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Perfil de leitura",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _profileChip(context, "Padrão", ReadingProfile.standard, settings.profile, controller),
                  _profileChip(context, "TDAH", ReadingProfile.adhd, settings.profile, controller),
                  _profileChip(context, "Dislexia", ReadingProfile.dyslexia, settings.profile, controller),
                  _profileChip(context, "Baixa Visão", ReadingProfile.lowVision, settings.profile, controller),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                "Tema",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const ThemeSelector(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: settings.darkMode,
                title: const Text("Modo escuro"),
                subtitle: const Text("Reduz brilho durante leitura"),
                onChanged: (_) {
                  controller.toggleDarkMode();
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: settings.nightReadingMode,
                title: const Text("Modo leitura noturna"),
                subtitle: const Text("Mais conforto em ambientes escuros"),
                onChanged: (_) {
                  controller.toggleNightReadingMode();
                },
              ),
              const Divider(),
              const Text(
                "Fonte e espaçamento",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              FontSelector(
                currentFont: settings.fontFamily,
                onChanged: controller.setFontFamily,
              ),
              _slider(
                icon: Icons.text_fields,
                title: "Tamanho da fonte",
                value: settings.fontSize,
                min: 14,
                max: 50,
                onChanged: controller.setFontSize,
              ),
              _slider(
                icon: Icons.format_line_spacing,
                title: "Altura da linha",
                value: settings.lineHeight,
                min: 1,
                max: 3,
                onChanged: controller.setLineHeight,
              ),
              _slider(
                icon: Icons.space_bar,
                title: "Espaçamento das letras",
                value: settings.letterSpacing,
                min: 0,
                max: 5,
                onChanged: controller.setLetterSpacing,
              ),
              _slider(
                icon: Icons.subject,
                title: "Espaço entre parágrafos",
                value: settings.paragraphSpacing,
                min: 0,
                max: 80,
                onChanged: controller.setParagraphSpacing,
              ),
              _slider(
                icon: Icons.auto_fix_high,
                title: "Intensidade Biônica",
                value: settings.bionicIntensity,
                min: 0.1,
                max: 1,
                onChanged: controller.setBionicIntensity,
              ),
              _slider(
                icon: Icons.fit_screen,
                title: "Largura do texto",
                value: settings.contentWidth,
                min: 400,
                max: 1200,
                onChanged: controller.setContentWidth,
              ),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: settings.focusMode,
                title: const Text("Modo foco"),
                subtitle: const Text("Diminui distrações durante leitura"),
                onChanged: (_) {
                  controller.toggleFocusMode();
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: settings.rulerEnabled,
                title: const Text("Régua de leitura"),
                subtitle: const Text("Ajuda manter o foco na linha atual"),
                onChanged: (_) {
                  controller.toggleRuler();
                },
              ),
              _slider(
                icon: Icons.height,
                title: "Altura da régua",
                value: settings.rulerHeight,
                min: 40,
                max: 180,
                onChanged: controller.setRulerHeight,
              ),
              _slider(
                icon: Icons.blur_on,
                title: "Transparência da régua",
                value: settings.rulerOpacity,
                min: 0.05,
                max: 0.8,
                onChanged: controller.setRulerOpacity,
              ),
              const Divider(),
              const Text(
                "Leitura por voz",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _slider(
                icon: Icons.speed,
                title: "Velocidade da voz",
                value: settings.speechRate,
                min: 0.2,
                max: 2,
                onChanged: controller.setSpeechRate,
              ),
              _slider(
                icon: Icons.record_voice_over,
                title: "Tom da voz",
                value: settings.speechPitch,
                min: 0.5,
                max: 2,
                onChanged: controller.setSpeechPitch,
              ),
              _slider(
                icon: Icons.volume_up,
                title: "Volume da voz",
                value: settings.speechVolume,
                min: 0,
                max: 1,
                onChanged: controller.setSpeechVolume,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.restart_alt),
                  label: const Text("Restaurar padrão"),
                  onPressed: () {
                    controller.resetSettings();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        const Text(
          "Configurações",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ],
    );
  }

  Widget _profileChip(
    BuildContext context,
    String title,
    ReadingProfile profile,
    ReadingProfile current,
    ReaderSettingsController controller,
  ) {
    final selected = profile == current;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => controller.applyProfile(profile),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF6D5DFB) : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? const Color(0xFF6D5DFB) : Colors.grey.shade300,
            ),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _slider({
    required IconData icon,
    required String title,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    final safeValue = value.clamp(min, max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon),
          title: Text(title),
          trailing: Text(
            safeValue.toStringAsFixed(1),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Slider(
          value: safeValue,
          min: min,
          max: max,
          divisions: 20,
          label: safeValue.toStringAsFixed(1),
          onChanged: onChanged,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}