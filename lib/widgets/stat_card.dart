import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  final String title;

  final String value;

  final String subtitle;

  final IconData icon;

  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding: const EdgeInsets.all(
        20,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(24),

        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withValues(
                  alpha: 0.05,
                ),

            blurRadius: 16,

            offset: const Offset(
              0,
              4,
            ),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,

            children: [
              Expanded(
                child: Text(
                  title,

                  style: const TextStyle(
                    fontSize: 16,

                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),

              Icon(
                icon,
                color: color,
              ),
            ],
          ),

          const Spacer(),

          Text(
            value,

            style: const TextStyle(
              fontSize: 30,

              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            subtitle,

            style: const TextStyle(
              color: Color(
                0xFF64748B,
              ),
            ),
          ),
        ],
      ),
    );
  }
}