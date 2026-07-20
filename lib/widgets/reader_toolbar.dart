import 'package:flutter/material.dart';

class ReaderToolbar extends StatelessWidget {
  final bool isPlaying;

  final VoidCallback onPlayPause;

  final VoidCallback onNext;

  final VoidCallback onPrevious;

  final VoidCallback onSettings;

  final VoidCallback onTheme;

  final VoidCallback onFocus;

  final VoidCallback onFavorite;

  final bool isFavorite;

  final bool focusEnabled;

  const ReaderToolbar({
    super.key,
    required this.isPlaying,
    required this.onPlayPause,
    required this.onNext,
    required this.onPrevious,
    required this.onSettings,
    required this.onTheme,
    required this.onFocus,
    required this.onFavorite,
    required this.isFavorite,
    required this.focusEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,

      child: Padding(
        padding: const EdgeInsets.only(
          bottom: 24,
        ),

        child: Container(
          padding:
              const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),

          decoration: BoxDecoration(
            color: const Color(
              0xFF161B24,
            ),

            borderRadius:
                BorderRadius.circular(
                  28,
                ),

            border: Border.all(
              color: Colors.white10,
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black
                    .withValues(
                      alpha: 0.30,
                    ),

                blurRadius: 30,
                offset: const Offset(
                  0,
                  10,
                ),
              ),
            ],
          ),

          child: Row(
            mainAxisSize:
                MainAxisSize.min,

            children: [
              // =====================
              // PREVIOUS
              // =====================

              _toolButton(
                icon:
                    Icons
                        .skip_previous_rounded,

                tooltip: 'Anterior',

                onTap: onPrevious,
              ),

              const SizedBox(width: 10),

              // =====================
              // PLAY
              // =====================

              Container(
                width: 64,
                height: 64,

                decoration:
                    BoxDecoration(
                      gradient:
                          const LinearGradient(
                            colors: [
                              Color(
                                0xFF6C63FF,
                              ),
                              Color(
                                0xFF4A6FFF,
                              ),
                            ],
                          ),

                      borderRadius:
                          BorderRadius.circular(
                            22,
                          ),
                    ),

                child: Material(
                  color:
                      Colors.transparent,

                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(
                          22,
                        ),

                    onTap:
                        onPlayPause,

                    child: Icon(
                      isPlaying
                          ? Icons.pause
                          : Icons
                              .play_arrow_rounded,

                      color:
                          Colors.white,

                      size: 34,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // =====================
              // NEXT
              // =====================

              _toolButton(
                icon:
                    Icons
                        .skip_next_rounded,

                tooltip: 'Próximo',

                onTap: onNext,
              ),

              const SizedBox(width: 18),

              _divider(),

              const SizedBox(width: 18),

              // =====================
              // FAVORITE
              // =====================

              _toolButton(
                icon:
                    isFavorite
                        ? Icons
                            .favorite_rounded
                        : Icons
                            .favorite_border_rounded,

                tooltip: 'Favorito',

                active: isFavorite,

                onTap: onFavorite,
              ),

              const SizedBox(width: 10),

              // =====================
              // FOCUS
              // =====================

              _toolButton(
                icon:
                    Icons
                        .center_focus_strong_rounded,

                tooltip: 'Modo foco',

                active:
                    focusEnabled,

                onTap: onFocus,
              ),

              const SizedBox(width: 10),

              // =====================
              // THEME
              // =====================

              _toolButton(
                icon:
                    Icons
                        .dark_mode_rounded,

                tooltip: 'Tema',

                onTap: onTheme,
              ),

              const SizedBox(width: 10),

              // =====================
              // SETTINGS
              // =====================

              _toolButton(
                icon:
                    Icons
                        .tune_rounded,

                tooltip:
                    'Configurações',

                onTap: onSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 36,
      color: Colors.white12,
    );
  }

  Widget _toolButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool active = false,
  }) {
    return Tooltip(
      message: tooltip,

      child: Material(
        color: Colors.transparent,

        child: InkWell(
          borderRadius:
              BorderRadius.circular(
                18,
              ),

          onTap: onTap,

          child: AnimatedContainer(
            duration: const Duration(
              milliseconds: 180,
            ),

            width: 52,
            height: 52,

            decoration: BoxDecoration(
              color:
                  active
                      ? const Color(
                        0xFF4A6FFF,
                      )
                      : Colors.white
                          .withValues(
                            alpha: 0.05,
                          ),

              borderRadius:
                  BorderRadius.circular(
                    18,
                  ),

              border: Border.all(
                color:
                    active
                        ? Colors
                            .transparent
                        : Colors.white10,
              ),
            ),

            child: Icon(
              icon,

              color:
                  active
                      ? Colors.white
                      : Colors.white70,
            ),
          ),
        ),
      ),
    );
  }
}