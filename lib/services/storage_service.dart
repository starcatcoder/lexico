import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/reader_settings.dart';


class StorageService {


  static SharedPreferences? _prefs;


  static const String settingsKey =
      'reader_settings';


  static const String storageVersionKey =
      'storage_version';


  static const String lastDocumentKey =
      'last_document';


  static const String readingProgressKey =
      'reading_progress';




  // ==========================================================
  // INIT
  // ==========================================================


  static Future<void> init() async {


    if (_prefs != null) {
      return;
    }


    _prefs =
        await SharedPreferences.getInstance();


    await _checkVersion();


  }






  static Future<void> _checkVersion() async {


    final version =
        prefs.getInt(
          storageVersionKey,
        );



    if (version == null) {


      await prefs.setInt(

        storageVersionKey,

        1,

      );


    }


  }






  static SharedPreferences get prefs {


    if (_prefs == null) {


      throw Exception(
        "StorageService não inicializado",
      );


    }


    return _prefs!;


  }







  // ==========================================================
  // CONFIGURAÇÕES DO LEITOR
  // ==========================================================


  static Future<void> saveReaderSettings(
    ReaderSettings settings,
  ) async {


    await init();



    try {


      final json =
          jsonEncode(
            settings.toMap(),
          );



      await prefs.setString(

        settingsKey,

        json,

      );



    } catch(e) {


      debugPrint(
        "Erro salvando configurações: $e",
      );


    }


  }







  static Future<ReaderSettings>
      loadReaderSettings() async {


    await init();



    try {


      final json =
          prefs.getString(
            settingsKey,
          );



      if (json == null) {


        return ReaderSettings
            .defaultSettings();


      }





      final data =
          jsonDecode(json);



      return ReaderSettings.fromMap(

        Map<String,dynamic>.from(
          data,
        ),

      );



    } catch(e) {


      debugPrint(
        "Erro carregando settings: $e",
      );



      return ReaderSettings
          .defaultSettings();



    }


  }







  // ==========================================================
  // ÚLTIMO DOCUMENTO
  // ==========================================================


  static Future<void> saveLastDocument(
    Map<String,dynamic> document,
  ) async {


    await init();



    try {


      await prefs.setString(

        lastDocumentKey,

        jsonEncode(
          document,
        ),

      );



    } catch(e) {


      debugPrint(
        "Erro salvando documento: $e",
      );


    }


  }







  static Future<Map<String,dynamic>?>
      loadLastDocument() async {


    await init();



    try {


      final json =
          prefs.getString(
            lastDocumentKey,
          );



      if(json == null) {


        return null;


      }



      return Map<String,dynamic>.from(

        jsonDecode(json),

      );



    } catch(e) {


      debugPrint(

        "Erro carregando documento: $e",

      );


      return null;


    }


  }







  // ==========================================================
  // PROGRESSO DE LEITURA
  // ==========================================================


  static Future<void> saveReadingProgress({


    required String documentId,


    required int wordIndex,


    required double progress,



  }) async {


    await init();



    try {



      await prefs.setString(


        readingProgressKey,


        jsonEncode({


          "documentId":
              documentId,


          "wordIndex":
              wordIndex,


          "progress":
              progress,


          "updatedAt":
              DateTime.now()
                  .toIso8601String(),


        }),


      );



    } catch(e) {


      debugPrint(

        "Erro salvando progresso: $e",

      );


    }


  }







  static Future<Map<String,dynamic>?>
      loadReadingProgress() async {


    await init();



    try {


      final json =
          prefs.getString(
            readingProgressKey,
          );



      if(json == null) {


        return null;


      }



      return Map<String,dynamic>.from(

        jsonDecode(json),

      );



    } catch(e) {


      debugPrint(

        "Erro carregando progresso: $e",

      );



      return null;


    }


  }








  // ==========================================================
  // LIMPEZA
  // ==========================================================


  static Future<void>
      clearSettings() async {


    await init();



    await prefs.remove(

      settingsKey,

    );


  }







  static Future<void>
      clearAll() async {


    await init();



    final version =

        prefs.getInt(

          storageVersionKey,

        );



    await prefs.clear();




    await prefs.setInt(

      storageVersionKey,

      version ?? 1,

    );



  }


}