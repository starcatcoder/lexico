// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reading_progress.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReadingProgressAdapter extends TypeAdapter<ReadingProgress> {
  @override
  final int typeId = 1;

  @override
  ReadingProgress read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReadingProgress(
      documentId: fields[0] as String,
      documentTitle: fields[1] as String,
      paragraphIndex: fields[2] as int,
      wordIndex: fields[3] as int,
      scrollOffset: fields[4] as double,
      progress: fields[5] as double,
      lastRead: fields[6] as DateTime,
      readingTimeSeconds: fields[7] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ReadingProgress obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.documentId)
      ..writeByte(1)
      ..write(obj.documentTitle)
      ..writeByte(2)
      ..write(obj.paragraphIndex)
      ..writeByte(3)
      ..write(obj.wordIndex)
      ..writeByte(4)
      ..write(obj.scrollOffset)
      ..writeByte(5)
      ..write(obj.progress)
      ..writeByte(6)
      ..write(obj.lastRead)
      ..writeByte(7)
      ..write(obj.readingTimeSeconds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReadingProgressAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
