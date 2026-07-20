// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LibraryItemAdapter extends TypeAdapter<LibraryItem> {
  @override
  final int typeId = 1;

  @override
  LibraryItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LibraryItem(
      id: fields[0] as String,
      title: fields[1] as String,
      filePath: fields[2] as String,
      previewText: fields[3] as String,
      importedAt: fields[4] as DateTime,
      lastOpened: fields[5] as DateTime,
      progress: fields[6] as double,
      wordCount: fields[7] as int,
      estimatedMinutes: fields[8] as int,
      documentType: fields[9] as String,
      author: fields[10] as String,
      currentWordIndex: fields[11] as int,
      pageCount: fields[12] as int,
      favorite: fields[13] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, LibraryItem obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.filePath)
      ..writeByte(3)
      ..write(obj.previewText)
      ..writeByte(4)
      ..write(obj.importedAt)
      ..writeByte(5)
      ..write(obj.lastOpened)
      ..writeByte(6)
      ..write(obj.progress)
      ..writeByte(7)
      ..write(obj.wordCount)
      ..writeByte(8)
      ..write(obj.estimatedMinutes)
      ..writeByte(9)
      ..write(obj.documentType)
      ..writeByte(10)
      ..write(obj.author)
      ..writeByte(11)
      ..write(obj.currentWordIndex)
      ..writeByte(12)
      ..write(obj.pageCount)
      ..writeByte(13)
      ..write(obj.favorite);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LibraryItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
