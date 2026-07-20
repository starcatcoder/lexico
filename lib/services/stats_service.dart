class StatsService {
  static int totalTextsProcessed = 0;

  static int totalWordsRead = 0;

  static double averageReadingSpeed = 0;

  static void registerReading({
    required int words,
    required double speed,
  }) {
    totalTextsProcessed++;

    totalWordsRead += words;

    averageReadingSpeed =
        speed;
  }
}
