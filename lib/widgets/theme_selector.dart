
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/reader_settings_controller.dart';

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ReaderSettingsController>();

    return Column(
      children: [
        _buildThemeTile(
          context,
          controller,
          title: 'Midnight Blue',
          subtitle: 'Tema equilibrado para leitura prolongada',
          color: const Color(0xFF6C63FF),
          preset: ReaderThemePreset.midnightBlue,
        ),

        const SizedBox(height: 12),

        _buildThemeTile(
          context,
          controller,
          title: 'OLED Black',
          subtitle: 'Alto contraste para ambientes escuros',
          color: Colors.black,
          preset: ReaderThemePreset.oledBlack,
        ),

        const SizedBox(height: 12),

        _buildThemeTile(
          context,
          controller,
          title: 'Forest Focus',
          subtitle: 'Tonalidade relaxante para concentração',
          color: const Color(0xFF36D399),
          preset: ReaderThemePreset.forestFocus,
        ),
      ],
    );
  }


  Widget _buildThemeTile(
    BuildContext context,
    ReaderSettingsController controller, {
    required String title,
    required String subtitle,
    required Color color,
    required ReaderThemePreset preset,
  }) {
    final selected = controller.preset == preset;

    return Semantics(
      button: true,
      selected: selected,
      label: '$title. $subtitle',

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),

          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.20),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),

        child: Material(
          color: Colors.transparent,

          child: InkWell(
            borderRadius: BorderRadius.circular(18),

            onTap: () {
              controller.setPreset(preset);
            },

            child: Container(
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),

                color: selected
                    ? color.withValues(alpha: 0.12)
                    : Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.35),

                border: Border.all(
                  color: selected
                      ? color
                      : Colors.transparent,
                  width: 2,
                ),
              ),

              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,

                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,

                      border: color == Colors.black
                          ? Border.all(
                              color: Colors.grey,
                              width: 1,
                            )
                          : null,
                    ),
                  ),


                  const SizedBox(width: 16),


                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Text(
                          title,

                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          subtitle,

                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),


                  AnimatedSwitcher(
                    duration:
                        const Duration(milliseconds: 200),

                    child: selected
                        ? Icon(
                            Icons.check_circle,
                            key: const ValueKey('selected'),
                            color: color,
                            size: 26,
                          )
                        : const SizedBox(
                            key: ValueKey('empty'),
                            width: 26,
                            height: 26,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
