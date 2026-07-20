import 'dart:io';

import 'package:flutter/foundation.dart';

import '../services/ocr/ocr_service.dart';
import '../services/ocr/ocr_models.dart';
import '../utils/text_cleaner.dart';


class IntelligentTextService {


  static final OCRService _ocrService =
      OCRService();



  static String prepare(String text) {

    try {

      final input =
          text.trim();


      return input.isEmpty
          ? ''
          : TextCleaner.normalizeSmart(input);


    } catch (e) {

      debugPrint(
        'Erro ao limpar texto: $e',
      );


      return '';

    }

  }





  static Future<String> processFile({

    required String rawExtractedText,

    required String filePath,

  }) async {


    try {


      final file =
          File(filePath);



      final prepared =
          prepare(rawExtractedText);




      // Texto já está bom
      if (

        prepared.length >= 50 &&

        getTextQualityScore(prepared) >= 0.60

      ) {

        return prepared;

      }





      // Arquivo não existe

      if (!await file.exists()) {

        return prepared;

      }





      debugPrint(
        'Texto com baixa qualidade. Iniciando OCR...',
      );





      final bytes =
          await file.readAsBytes();





      final OCRResult result =
          await _ocrService.processImage(

            bytes: bytes,

            documentId:
                file.path,

          );





      if (!result.success) {

        debugPrint(
          'OCR não conseguiu extrair texto',
        );

        return prepared;

      }





      final cleanOCR =
          prepare(result.text);




      return cleanOCR.isEmpty

          ? prepared

          : cleanOCR;



    } catch (e) {


      debugPrint(
        'Erro no IntelligentTextService: $e',
      );


      return prepare(rawExtractedText);


    }


  }







  static double getTextQualityScore(
      String text) {


    final clean =
        text.replaceAll(
          RegExp(r'\s+'),
          '',
        );



    if(clean.isEmpty){

      return 0;

    }




    final readable =
        clean.replaceAll(

          RegExp(
            r'[^a-zA-ZÀ-ÿ0-9]',
          ),

          '',

        ).length;




    return readable /
        clean.length;


  }


}