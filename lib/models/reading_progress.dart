import 'package:hive/hive.dart';

part 'reading_progress.g.dart';

@HiveType(typeId: 0)
class ReadingProgress extends HiveObject {
@HiveField(0)
String documentId;

@HiveField(1)
String documentTitle;

@HiveField(2)
int currentWordIndex;

@HiveField(3)
int currentParagraphIndex;

@HiveField(4)
double progress;

@HiveField(5)
DateTime lastRead;

@HiveField(6)
bool completed;

ReadingProgress({
required this.documentId,
required this.documentTitle,
required this.currentWordIndex,
required this.currentParagraphIndex,
required this.progress,
required this.lastRead,
this.completed = false,
});
}
