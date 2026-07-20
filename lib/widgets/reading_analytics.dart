import 'package:flutter/material.dart';

class ReadingAnalyticsWidget
    extends StatelessWidget {
  final int totalWords;

  final int totalSessions;

  final int readingMinutes;

  final double averageSpeed;

  final int streak;

  const ReadingAnalyticsWidget({
    super.key,

    required this.totalWords,

    required this.totalSessions,

    required this.readingMinutes,

    required this.averageSpeed,

    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(
        28,
      ),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [
            Color(0xFF111827),
            Color(0xFF1E293B),
          ],
        ),

        borderRadius:
            BorderRadius.circular(30),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.15,
            ),

            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          // =========================
          // HEADER
          // =========================

          Row(
            children: [
              Container(
                width: 52,
                height: 52,

                decoration: BoxDecoration(
                  color: Colors.white
                      .withValues(
                        alpha: 0.10,
                      ),

                  borderRadius:
                      BorderRadius.circular(
                        16,
                      ),
                ),

                child: const Icon(
                  Icons.analytics_rounded,
                  color: Colors.white,
                ),
              ),

              const SizedBox(width: 16),

              const Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [
                    Text(
                      'Reading Analytics',

                      style: TextStyle(
                        color:
                            Colors.white,

                        fontSize: 24,

                        fontWeight:
                            FontWeight
                                .bold,
                      ),
                    ),

                    SizedBox(height: 4),

                    Text(
                      'Seu desempenho de leitura',

                      style: TextStyle(
                        color:
                            Colors.white70,

                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // =========================
          // GRID
          // =========================

          GridView.count(
            shrinkWrap: true,

            physics:
                const NeverScrollableScrollPhysics(),

            crossAxisCount: 2,

            mainAxisSpacing: 18,

            crossAxisSpacing: 18,

            childAspectRatio: 1.6,

            children: [
              _card(
                title: 'Palavras',
                value:
                    totalWords.toString(),
                icon:
                    Icons.menu_book_rounded,
                color:
                    const Color(
                      0xFF6C63FF,
                    ),
              ),

              _card(
                title: 'Sessões',
                value:
                    totalSessions
                        .toString(),
                icon:
                    Icons.timer_rounded,
                color:
                    const Color(
                      0xFF00C896,
                    ),
              ),

              _card(
                title: 'Minutos',
                value:
                    readingMinutes
                        .toString(),
                icon:
                    Icons.access_time,
                color:
                    const Color(
                      0xFFFFB020,
                    ),
              ),

              _card(
                title: 'Velocidade',
                value:
                    '${averageSpeed.toStringAsFixed(0)} WPM',
                icon:
                    Icons.speed_rounded,
                color:
                    const Color(
                      0xFFFF6B6B,
                    ),
              ),
            ],
          ),

          const SizedBox(height: 26),

          // =========================
          // STREAK
          // =========================

          Container(
            padding:
                const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 18,
                ),

            decoration: BoxDecoration(
              color: Colors.white
                  .withValues(
                    alpha: 0.06,
                  ),

              borderRadius:
                  BorderRadius.circular(
                    22,
                  ),

              border: Border.all(
                color: Colors.white
                    .withValues(
                      alpha: 0.08,
                    ),
              ),
            ),

            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,

                  decoration: BoxDecoration(
                    color: const Color(
                      0xFFFF8A00,
                    ).withValues(
                      alpha: 0.15,
                    ),

                    borderRadius:
                        BorderRadius.circular(
                          18,
                        ),
                  ),

                  child: const Icon(
                    Icons.local_fire_department,
                    color:
                        Color(0xFFFF8A00),
                    size: 32,
                  ),
                ),

                const SizedBox(width: 18),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [
                      const Text(
                        'Sequência atual',

                        style: TextStyle(
                          color:
                              Colors.white70,

                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(
                        height: 4,
                      ),

                      Text(
                        '$streak dias seguidos',

                        style:
                            const TextStyle(
                              color:
                                  Colors
                                      .white,

                              fontSize: 22,

                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({
    required String title,

    required String value,

    required IconData icon,

    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(
        18,
      ),

      decoration: BoxDecoration(
        color: Colors.white.withValues(
          alpha: 0.06,
        ),

        borderRadius:
            BorderRadius.circular(22),

        border: Border.all(
          color: Colors.white
              .withValues(
                alpha: 0.06,
              ),
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,

                decoration: BoxDecoration(
                  color: color.withValues(
                    alpha: 0.15,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                        14,
                      ),
                ),

                child: Icon(
                  icon,
                  color: color,
                  size: 22,
                ),
              ),

              const Spacer(),
            ],
          ),

          const Spacer(),

          Text(
            value,

            style: const TextStyle(
              color: Colors.white,

              fontSize: 24,

              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,

            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}