import 'package:hive/hive.dart';

part 'library_item.g.dart';

@HiveType(typeId: 1)
class LibraryItem extends HiveObject {

  // =====================================================
  // IDENTIFICAÇÃO
  // =====================================================

  @HiveField(0)
  final String id;


  // =====================================================
  // INFORMAÇÕES DO DOCUMENTO
  // =====================================================

  @HiveField(1)
  final String title;


  @HiveField(2)
  final String filePath;


  @HiveField(3)
  final String previewText;


  @HiveField(4)
  final DateTime importedAt;



  // =====================================================
  // ÚLTIMO ACESSO
  // =====================================================

  @HiveField(5)
  DateTime lastOpened;



  // =====================================================
  // PROGRESSO DE LEITURA
  // =====================================================

  /// Valor entre 0.0 e 1.0
  @HiveField(6)
  double progress;



  // =====================================================
  // ESTATÍSTICAS
  // =====================================================

  @HiveField(7)
  final int wordCount;


  /// Tempo estimado de leitura em minutos
  @HiveField(8)
  final int estimatedMinutes;



  // =====================================================
  // CLASSIFICAÇÃO DO DOCUMENTO
  // =====================================================

  /// livro, artigo, documento
  @HiveField(9)
  final String documentType;



  /// Autor encontrado pelo parser/OCR
  @HiveField(10)
  final String author;



  // =====================================================
  // POSIÇÃO DE LEITURA
  // =====================================================

  /// Palavra atual para continuar leitura
  @HiveField(11)
  int currentWordIndex;



  /// Quantidade de páginas PDF
  @HiveField(12)
  final int pageCount;



  // =====================================================
  // FAVORITOS
  // =====================================================

  @HiveField(13)
  bool favorite;



  // =====================================================
  // CONSTRUTOR
  // =====================================================

  LibraryItem({

    required this.id,

    required this.title,

    required this.filePath,

    required this.previewText,

    required this.importedAt,

    required this.lastOpened,

    required this.progress,

    required this.wordCount,

    required this.estimatedMinutes,


    this.documentType = "documento",

    this.author = "Desconhecido",

    this.currentWordIndex = 0,

    this.pageCount = 0,

    this.favorite = false,

  });



  // =====================================================
  // ATUALIZAR PROGRESSO
  // =====================================================

  void updateProgress({

    required double newProgress,

    required int wordIndex,

  }) {

    progress =
        newProgress.clamp(0.0, 1.0);


    currentWordIndex =
        wordIndex < 0
            ? 0
            : wordIndex;


    lastOpened =
        DateTime.now();

  }



  // =====================================================
  // ATUALIZAR FAVORITO
  // =====================================================

  void toggleFavorite() {

    favorite =
        !favorite;

  }



  // =====================================================
  // CÓPIA SEGURA
  // =====================================================

  LibraryItem copyWith({

    double? progress,

    DateTime? lastOpened,

    int? currentWordIndex,

    bool? favorite,

  }) {

    return LibraryItem(

      id: id,

      title: title,

      filePath: filePath,

      previewText: previewText,

      importedAt: importedAt,

      lastOpened:
          lastOpened ??
          this.lastOpened,

      progress:
          progress ??
          this.progress,

      wordCount:
          wordCount,

      estimatedMinutes:
          estimatedMinutes,

      documentType:
          documentType,

      author:
          author,

      currentWordIndex:
          currentWordIndex ??
          this.currentWordIndex,

      pageCount:
          pageCount,

      favorite:
          favorite ??
          this.favorite,

    );

  }



  // =====================================================
  // INFORMAÇÕES ÚTEIS
  // =====================================================

  bool get hasProgress =>
      progress > 0;


  bool get completed =>
      progress >= 1.0;



  String get progressText {

    final percent =
        (progress * 100).round();

    return "$percent%";

  }



  @override
  String toString() {

    return
        'LibraryItem('
        'title: $title, '
        'progress: $progress, '
        'type: $documentType'
        ')';

  }

}