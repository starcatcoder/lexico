// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reading_progress.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReadingProgressAdapter extends TypeAdapter<ReadingProgress> {
  @override
  final int typeId = 0;

  @override
  ReadingProgress read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReadingProgress(
      documentId: fields[0] as String,
      documentTitle: fields[1] as String,
      currentWordIndex: fields[2] as int,
      currentParagraphIndex: fields[3] as int,
      progress: fields[4] as double,
      lastRead: fields[5] as DateTime,
      completed: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, ReadingProgress obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.documentId)
      ..writeByte(1)
      ..write(obj.documentTitle)
      ..writeByte(2)
      ..write(obj.currentWordIndex)
      ..writeByte(3)
      ..write(obj.currentParagraphIndex)
      ..writeByte(4)
      ..write(obj.progress)
      ..writeByte(5)
      ..write(obj.lastRead)
      ..writeByte(6)
      ..write(obj.completed);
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
