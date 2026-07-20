import 'package:hive/hive.dart';

part 'favorite_item.g.dart';

@HiveType(typeId: 2)
class FavoriteItem extends HiveObject {

  @HiveField(0)
  final String id;


  @HiveField(1)
  final String documentId;


  @HiveField(2)
  final String title;


  @HiveField(3)
  final String text;


  @HiveField(4)
  final String context;


  @HiveField(5)
  final DateTime createdAt;


  @HiveField(6)
  final int wordIndex;



  FavoriteItem({

    required this.id,

    this.documentId = '',

    required this.title,

    required this.text,

    this.context = '',

    DateTime? createdAt,

    this.wordIndex = 0,

  }) : createdAt = createdAt ?? DateTime.now();



  FavoriteItem copyWith({

    String? id,

    String? documentId,

    String? title,

    String? text,

    String? context,

    DateTime? createdAt,

    int? wordIndex,

  }) {

    return FavoriteItem(

      id: id ?? this.id,

      documentId: documentId ?? this.documentId,

      title: title ?? this.title,

      text: text ?? this.text,

      context: context ?? this.context,

      createdAt: createdAt ?? this.createdAt,

      wordIndex: wordIndex ?? this.wordIndex,

    );

  }

}