import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../models/library_item.dart';



class LibraryService {



  static const String _boxName =
      'library_box';





  // =====================================================
  // BOX SEGURO
  // =====================================================


  Future<Box<LibraryItem>> get _box async {


    try {


      if(!Hive.isBoxOpen(_boxName)){


        return await Hive.openBox<LibraryItem>(
          _boxName,
        );


      }


      return Hive.box<LibraryItem>(
        _boxName,
      );


    }

    catch(e){


      debugPrint(
        "Erro Hive Library: $e",
      );


      rethrow;


    }


  }









  // =====================================================
  // ADICIONAR
  // =====================================================


  Future<void> addDocument(
    LibraryItem item,
  ) async {


    final box =
        await _box;



    await box.put(
      item.id,
      item,
    );


  }









  // =====================================================
  // TODOS DOCUMENTOS
  // =====================================================


  Future<List<LibraryItem>>
      getAllDocuments() async {


    final box =
        await _box;



    final items =
        box.values.toList();



    items.sort(

      (a,b)=>

          b.lastOpened.compareTo(
            a.lastOpened,
          ),

    );



    return items;


  }









  // =====================================================
  // BUSCAR
  // =====================================================


  Future<LibraryItem?> getDocument(
    String id,
  ) async {


    final box =
        await _box;


    return box.get(id);


  }









  // =====================================================
  // ATUALIZAR
  // =====================================================


  Future<void> updateDocument(
    LibraryItem item,
  ) async {


    final box =
        await _box;


    await box.put(
      item.id,
      item,
    );


  }









  // =====================================================
  // PROGRESSO KINDLE
  // =====================================================


  Future<void> updateProgress({


    required String id,


    required double progress,


    required int currentWordIndex,


  }) async {



    final box =
        await _box;



    final item =
        box.get(id);



    if(item == null){

      return;

    }




    item.updateProgress(

      newProgress:
          progress,

      wordIndex:
          currentWordIndex,

    );



    await item.save();


  }









  // =====================================================
  // FAVORITOS
  // =====================================================


  Future<void> toggleFavorite(
    String id,
  ) async {


    final box =
        await _box;



    final item =
        box.get(id);



    if(item == null){

      return;

    }




    item.toggleFavorite();



    await item.save();


  }









  Future<List<LibraryItem>>
      getFavorites() async {


    final box =
        await _box;



    return box.values
        .where(
          (item)=>
              item.favorite,
        )
        .toList();


  }









  // =====================================================
  // HISTÓRICO
  // =====================================================


  Future<List<LibraryItem>>
      getHistory() async {


    final box =
        await _box;



    final items =
        box.values.toList();



    items.sort(

      (a,b)=>

          b.lastOpened.compareTo(
            a.lastOpened,
          ),

    );



    return items;


  }









  // =====================================================
  // REMOVER
  // =====================================================


  Future<void> deleteDocument(
    String id,
  ) async {


    final box =
        await _box;



    await box.delete(
      id,
    );


  }









  // =====================================================
  // LIMPAR
  // =====================================================


  Future<void> clearLibrary() async {


    final box =
        await _box;



    await box.clear();


  }





}