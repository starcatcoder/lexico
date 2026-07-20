import 'package:flutter/material.dart';

class ReadingToolbar extends StatelessWidget {
  final bool isPlaying;
  final bool hasText;

  final int currentIndex;
  final int totalItems;
  final int estimatedRemainingMinutes;

  final VoidCallback onPlayPause;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<double> onSeek;

  const ReadingToolbar({
    super.key,
    required this.isPlaying,
    required this.hasText,
    required this.currentIndex,
    required this.totalItems,
    required this.estimatedRemainingMinutes,
    required this.onPlayPause,
    required this.onPrevious,
    required this.onNext,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final progress =
        totalItems == 0 ? 0 : ((currentIndex + 1) / totalItems * 100).round();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          top: BorderSide(
            color: theme.dividerColor.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Progresso: $progress% • $estimatedRemainingMinutes min restantes',
                  style: TextStyle(
                    color: theme.textTheme.bodyMedium?.color?.withValues(
                      alpha: 0.7,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Slider(
            value: totalItems == 0
                ? 0
                : currentIndex.toDouble().clamp(
                    0,
                    (totalItems - 1).toDouble(),
                  ),
            min: 0,
            max: totalItems == 0
                ? 1
                : (totalItems - 1).toDouble(),
            onChanged: hasText ? onSeek : null,
          ),

          const SizedBox(height: 4),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                iconSize: 32,
                icon: const Icon(
                  Icons.skip_previous_rounded,
                ),
                onPressed: hasText ? onPrevious : null,
              ),

              const SizedBox(width: 12),

              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: const Color(0xFF4A6FFF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: hasText ? onPlayPause : null,
                icon: Icon(
                  isPlaying
                      ? Icons.pause
                      : Icons.play_arrow_rounded,
                ),
                label: Text(
                  isPlaying
                      ? 'Pausar'
                      : 'Ouvir',
                ),
              ),

              const SizedBox(width: 12),

              IconButton(
                iconSize: 32,
                icon: const Icon(
                  Icons.skip_next_rounded,
                ),
                onPressed: hasText ? onNext : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}