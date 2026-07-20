import 'package:hive/hive.dart';

part 'reading_progress.g.dart';

@HiveType(typeId: 1)
class ReadingProgress extends HiveObject {
  @HiveField(0)
  String documentId;

  @HiveField(1)
  String documentTitle;

  @HiveField(2)
  int paragraphIndex;

  @HiveField(3)
  int wordIndex;

  @HiveField(4)
  double scrollOffset;

  @HiveField(5)
  double progress;

  @HiveField(6)
  DateTime lastRead;

  @HiveField(7)
  int readingTimeSeconds;

  ReadingProgress({
    required this.documentId,
    required this.documentTitle,
    required this.paragraphIndex,
    required this.wordIndex,
    required this.scrollOffset,
    required this.progress,
    required this.lastRead,
    required this.readingTimeSeconds,
  });
}