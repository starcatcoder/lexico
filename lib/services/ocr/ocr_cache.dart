import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'ocr_models.dart';



class OCRCache {


  static const String _prefix =
      "ocr_document_";


  static const int _cacheVersion = 1;


  SharedPreferences? _prefs;



  Future<SharedPreferences> get prefs async {

    return _prefs ??=
        await SharedPreferences.getInstance();

  }





  // ============================================================
  // SAVE
  // ============================================================


  /// Salva resultado OCR
  Future<void> save({

    required String documentId,

    required OCRResult result,

  }) async {


    try {


      final storage =
          await prefs;



      final data = {


        "version":
            _cacheVersion,


        "createdAt":
            DateTime.now()
            .toIso8601String(),



        "success":
            result.success,



        "text":
            result.text,



        "confidence":
            result.confidence,



        "usedOCR":
            result.usedOCR,



        "pageCount":
            result.pageCount,



        "warnings":
            result.warnings,



        "statistics": {


          "totalPages":
              result.statistics.totalPages,



          "processedPages":
              result.statistics.processedPages,



          "characters":
              result.statistics.characters,



          "words":
              result.statistics.words,

        }

      };




      await storage.setString(

        _key(documentId),

        jsonEncode(data),

      );



    }

    catch(e){

      throw Exception(
        "Erro ao salvar cache OCR: $e",
      );

    }


  }







  // ============================================================
  // GET
  // ============================================================


  /// Recupera OCR salvo
  Future<OCRResult?> get(

    String documentId,

  ) async {



    try {


      final storage =
          await prefs;



      final json =
          storage.getString(

            _key(documentId),

          );



      if(json == null){

        return null;

      }




      final data =
          jsonDecode(json);




      // Cache antigo ou incompatível

      if(
        data["version"] != _cacheVersion
      ){

        await clear(documentId);

        return null;

      }





      final statistics =
          data["statistics"] ?? {};




      return OCRResult(



        success:
            data["success"] ?? false,



        text:
            data["text"] ?? "",



        confidence:
            (data["confidence"] ?? 0)
            .toDouble(),



        usedOCR:
            data["usedOCR"] ?? false,



        usedCache:
            true,



        wasPreProcessed:
            false,



        pageCount:
            data["pageCount"] ?? 0,



        processingTime:
            Duration.zero,



        warnings:
            List<String>.from(

              data["warnings"] ?? [],

            ),




        statistics:

            OCRStatistics(


              totalPages:
                  statistics["totalPages"]
                  ?? 0,



              processedPages:
                  statistics["processedPages"]
                  ?? 0,



              characters:
                  statistics["characters"]
                  ?? 0,



              words:
                  statistics["words"]
                  ?? 0,


            ),



      );



    }


    catch(e){


      return null;


    }



  }







  // ============================================================
  // CLEAR
  // ============================================================


  /// Remove cache de documento
  Future<void> clear(

    String documentId,

  ) async {



    final storage =
        await prefs;



    await storage.remove(

      _key(documentId),

    );


  }







  /// Remove todos caches OCR
  Future<void> clearAll() async {



    final storage =
        await prefs;




    final keys =
        storage
        .getKeys()
        .where(

          (key)=>
              key.startsWith(_prefix),

        )
        .toList();




    await Future.wait(

      keys.map(

        (key)=>
            storage.remove(key),

      ),

    );



  }








  // ============================================================
  // HELPERS
  // ============================================================



  String _key(
    String documentId,
  ){

    return
        _prefix +
        _sanitizeId(documentId);

  }






  String _sanitizeId(

    String id,

  ){

    return id
        .trim()
        .replaceAll(

          RegExp(
            r'[^a-zA-Z0-9_-]',
          ),

          '_',

        );

  }



}