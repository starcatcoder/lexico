import 'package:flutter/foundation.dart';

import '../models/library_item.dart';
import '../services/library_service.dart';



class LibraryController extends ChangeNotifier {



  final LibraryService _service;



  LibraryController({
    LibraryService? service,
  }) :
      _service =
          service ?? LibraryService();





  // =====================================================
  // ESTADO
  // =====================================================


  List<LibraryItem> _documents = [];


  bool _loading = false;


  String? _error;


  String _search = "";





  // =====================================================
  // GETTERS
  // =====================================================


  List<LibraryItem> get documents =>
      List.unmodifiable(
        _filteredDocuments,
      );



  List<LibraryItem> get allDocuments =>
      List.unmodifiable(
        _documents,
      );



  bool get loading =>
      _loading;



  String? get error =>
      _error;



  bool get hasDocuments =>
      _documents.isNotEmpty;





  List<LibraryItem> get _filteredDocuments {


    if(_search.trim().isEmpty){

      return _documents;

    }



    final query =
        _search.toLowerCase();



    return _documents.where((doc){

      return doc.title
              .toLowerCase()
              .contains(query)

          ||

          doc.documentType
              .toLowerCase()
              .contains(query)

          ||

          doc.author
              .toLowerCase()
              .contains(query);

    }).toList();


  }





  // =====================================================
  // BUSCA
  // =====================================================


  void search(
    String value,
  ){

    _search =
        value;


    notifyListeners();

  }








  // =====================================================
  // CARREGAR BIBLIOTECA
  // =====================================================


  Future<void> loadLibrary() async {


    try {


      _setLoading(true);


      _documents =
          await _service.getAllDocuments();



      _documents.sort(
        (a,b)=>
            b.lastOpened.compareTo(
              a.lastOpened,
            ),
      );



      _error = null;


    }

    catch(e){


      _error =
          "Erro ao carregar biblioteca: $e";


      debugPrint(
        _error,
      );


    }


    finally{


      _setLoading(false);


    }


  }








  // =====================================================
  // ADICIONAR
  // =====================================================


  Future<bool> addDocument(
    LibraryItem item,
  ) async {



    try {


      await _service.addDocument(
        item,
      );


      await loadLibrary();


      return true;


    }

    catch(e){


      _error =
          "Erro ao adicionar documento: $e";


      notifyListeners();


      return false;


    }


  }









  // =====================================================
  // REMOVER
  // =====================================================


  Future<bool> deleteDocument(
    String id,
  ) async {


    try{


      await _service.deleteDocument(
        id,
      );


      _documents.removeWhere(
        (doc)=>
            doc.id == id,
      );


      notifyListeners();



      return true;


    }

    catch(e){


      _error =
          "Erro ao remover documento: $e";


      notifyListeners();


      return false;


    }


  }









  // =====================================================
  // ABRIR DOCUMENTO
  // =====================================================


  Future<LibraryItem?> openDocument(
    String id,
  ) async {


    try{


      final document =
          await _service.getDocument(
            id,
          );



      if(document == null){

        return null;

      }



      document.lastOpened =
          DateTime.now();



      await document.save();



      final index =
          _documents.indexWhere(
            (item)=>
                item.id == id,
          );



      if(index != -1){

        _documents[index] =
            document;

      }



      notifyListeners();



      return document;


    }

    catch(e){


      _error =
          "Erro ao abrir documento: $e";


      notifyListeners();


      return null;


    }


  }









  // =====================================================
  // PROGRESSO
  // =====================================================


  Future<void> updateProgress({


    required String id,


    required double progress,


    required int currentWordIndex,


  }) async {



    try{


      await _service.updateProgress(


        id: id,


        progress: progress,


        currentWordIndex:
            currentWordIndex,


      );



      final index =
          _documents.indexWhere(
            (doc)=>
                doc.id == id,
          );



      if(index != -1){


        _documents[index]
            .updateProgress(

              newProgress:
                  progress,

              wordIndex:
                  currentWordIndex,

            );


      }



      notifyListeners();



    }

    catch(e){


      debugPrint(
        "Erro progresso: $e",
      );


    }


  }









  // =====================================================
  // FAVORITOS
  // =====================================================


  Future<void> toggleFavorite(
    String id,
  ) async {



    try{


      await _service.toggleFavorite(
        id,
      );



      final index =
          _documents.indexWhere(
            (doc)=>
                doc.id == id,
          );



      if(index != -1){


        _documents[index]
            .toggleFavorite();


        await _documents[index]
            .save();


      }



      notifyListeners();



    }

    catch(e){


      _error =
          "Erro favorito: $e";


      notifyListeners();


    }


  }









  List<LibraryItem> get favorites {


    return _documents
        .where(
          (item)=>
              item.favorite,
        )
        .toList();


  }









  List<LibraryItem> get history {


    final result =
        [..._documents];



    result.sort(
      (a,b)=>
          b.lastOpened.compareTo(
            a.lastOpened,
          ),
    );


    return result;


  }









  // =====================================================
  // LIMPAR
  // =====================================================


  Future<void> clearLibrary() async {


    try{


      await _service.clearLibrary();



      _documents.clear();



      notifyListeners();


    }

    catch(e){


      _error =
          "Erro ao limpar biblioteca";


      notifyListeners();


    }


  }









  // =====================================================
  // HELPERS
  // =====================================================


  void _setLoading(
    bool value,
  ){


    if(_loading == value){

      return;

    }


    _loading =
        value;


    notifyListeners();


  }




}