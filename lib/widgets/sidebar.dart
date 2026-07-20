
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/reader_settings_controller.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final settings =
        context.watch<ReaderSettingsController>().settings;

    final isDark = settings.darkMode;

    final backgroundColor =
        isDark ? settings.darkCard : Colors.white;

    final textColor =
        isDark
            ? Colors.white
            : const Color(0xFF111827);

    final dividerColor =
        isDark
            ? Colors.white12
            : Colors.grey.shade200;

    return Container(
      width: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          right: BorderSide(
            color: dividerColor,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),

          Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                color: settings.accentColor,
                size: 34,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  'FocusReady',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight:
                        FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 40),

          _item(
            context,
            icon: Icons.home_rounded,
            title: 'Início',
            textColor: textColor,
            onTap: () {
              Navigator.pushNamed(
                context,
                '/',
              );
            },
          ),

          _item(
            context,
            icon: Icons.history_rounded,
            title: 'Histórico',
            textColor: textColor,
            onTap: () {},
          ),

          _item(
            context,
            icon:
                Icons.favorite_border_rounded,
            title: 'Favoritos',
            textColor: textColor,
            onTap: () {},
          ),

          _item(
            context,
            icon:
                Icons.picture_as_pdf_rounded,
            title: 'PDFs',
            textColor: textColor,
            onTap: () {},
          ),

          _item(
            context,
            icon: Icons.settings_rounded,
            title: 'Configurações',
            textColor: textColor,
            onTap: () {},
          ),

          const Spacer(),

          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: settings.accentColor
                  .withValues(alpha: 0.08),
              borderRadius:
                  BorderRadius.circular(
                16,
              ),
            ),
            child: SwitchListTile(
              contentPadding:
                  EdgeInsets.zero,
              value: settings.focusMode,
              onChanged: (_) {
                context
                    .read<
                        ReaderSettingsController>()
                    .toggleFocusMode();
              },
              title: Text(
                'Modo Foco',
                style: TextStyle(
                  color: textColor,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
              activeThumbColor:
                  settings.accentColor,
              activeTrackColor:
                  settings.accentColor
                      .withValues(
                alpha: 0.35,
              ),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'FocusReady PRO',
            style: TextStyle(
              color: textColor.withValues(
                alpha: 0.5,
              ),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius:
              BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: textColor,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
