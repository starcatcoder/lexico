import 'package:flutter/material.dart';

class EmptyStatePremium extends StatelessWidget {
  final String title;

  final String subtitle;

  final IconData icon;

  final String? buttonText;

  final VoidCallback? onPressed;

  const EmptyStatePremium({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.buttonText,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 520,
        ),

        padding: const EdgeInsets.all(40),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(32),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: 0.05,
              ),

              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),

        child: Column(
          mainAxisSize:
              MainAxisSize.min,

          children: [
            // =========================
            // ICON
            // =========================

            Container(
              width: 120,
              height: 120,

              decoration: BoxDecoration(
                gradient:
                    const LinearGradient(
                      colors: [
                        Color(0xFF6C63FF),
                        Color(0xFF8B7BFF),
                      ],
                    ),

                borderRadius:
                    BorderRadius.circular(
                      30,
                    ),
              ),

              child: Icon(
                icon,
                size: 60,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 28),

            // =========================
            // TITLE
            // =========================

            Text(
              title,
              textAlign:
                  TextAlign.center,

              style: const TextStyle(
                fontSize: 30,
                fontWeight:
                    FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),

            const SizedBox(height: 14),

            // =========================
            // SUBTITLE
            // =========================

            Text(
              subtitle,
              textAlign:
                  TextAlign.center,

              style: TextStyle(
                fontSize: 17,
                height: 1.6,
                color:
                    Colors.grey.shade600,
              ),
            ),

            // =========================
            // BUTTON
            // =========================

            if (buttonText != null &&
                onPressed != null) ...[
              const SizedBox(height: 32),

              SizedBox(
                height: 56,

                child: ElevatedButton.icon(
                  onPressed: onPressed,

                  icon: const Icon(
                    Icons.arrow_forward,
                  ),

                  label: Text(
                    buttonText!,
                  ),

                  style:
                      ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(
                              0xFF6C63FF,
                            ),

                        foregroundColor:
                            Colors.white,

                        padding:
                            const EdgeInsets.symmetric(
                              horizontal: 28,
                            ),

                        shape:
                            RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(
                                    18,
                                  ),
                            ),

                        textStyle:
                            const TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                      ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}