import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'ocr_models.dart';
import 'ocr_cache.dart';
import 'ocr_preprocessor.dart';
import 'ocr_progress.dart';



class OCREngine {


  final OCRPreprocessor preprocessor;

  final OCRCache cache;



  OCREngine({

    OCRPreprocessor? preprocessor,

    OCRCache? cache,

  })

      :

        preprocessor =
            preprocessor ?? OCRPreprocessor(),


        cache =
            cache ?? OCRCache();







  Future<OCRResult> processImage({

    required Uint8List imageBytes,

    String? documentId,

    OCRProgress? progress,

  })

  async {



    final timer =
        Stopwatch()
          ..start();




    try {


      // =====================================================
      // CACHE
      // =====================================================


      if(documentId != null){


        final cached =
            await cache.get(
              documentId,
            );



        if(cached != null){


          progress?.complete();



          return OCRResult(


            success:
                cached.success,


            text:
                cached.text,


            confidence:
                cached.confidence,


            usedOCR:
                cached.usedOCR,


            usedCache:
                true,


            wasPreProcessed:
                cached.wasPreProcessed,


            pageCount:
                cached.pageCount,


            processingTime:
                cached.processingTime,


            warnings:
                cached.warnings,


            statistics:
                cached.statistics,

          );


        }


      }








      // =====================================================
      // PREPROCESSAMENTO
      // =====================================================


      progress?.setPreparing();




      final processedImage =
          await preprocessor.process(
            imageBytes,
          );





      if(processedImage.bytes.isEmpty){


        return _errorResult(

          timer,

          "Imagem inválida após processamento",

        );


      }






      progress?.startProcessing();








      // =====================================================
      // OCR
      // =====================================================


      final text =
          await _runOCR(
            processedImage.bytes,
          );





      final cleanText =
          text.trim();





      final words =

          cleanText
              .split(
                RegExp(r'\s+'),
              )
              .where(
                (e)=>e.isNotEmpty,
              )
              .length;





      timer.stop();






      final result =
          OCRResult(



            success:
                cleanText.isNotEmpty,



            text:
                cleanText,



            confidence:
                cleanText.isEmpty
                    ? 0
                    : 1.0,



            usedOCR:
                true,



            usedCache:
                false,



            wasPreProcessed:
                true,



            pageCount:
                1,



            processingTime:
                timer.elapsed,



            warnings:

                cleanText.isEmpty

                ?

                const [

                  "OCR não encontrou texto"

                ]

                :

                const [],






            statistics:


                OCRStatistics(

                  totalPages:
                      1,


                  processedPages:

                      cleanText.isEmpty
                      ?
                      0
                      :
                      1,


                  characters:
                      cleanText.length,


                  words:
                      words,

                ),



          );








      // =====================================================
      // CACHE
      // =====================================================


      if(

        documentId != null &&

        result.success

      ){


        await cache.save(

          documentId:
              documentId,


          result:
              result,

        );


      }






      progress?.complete();




      return result;



    }



    catch(e){



      debugPrint(

        "Erro no OCR Engine: $e",

      );




      progress?.fail();




      return _errorResult(

        timer,

        "Erro OCR: $e",

      );



    }



  }









  // =====================================================
  // MOTOR OCR ML KIT
  // =====================================================


  Future<String> _runOCR(

    Uint8List bytes,

  )

  async {



    File? tempFile;



    final recognizer =
        TextRecognizer(

          script:
              TextRecognitionScript.latin,

        );



    try {



      final directory =
          await getTemporaryDirectory();




      tempFile =
          File(

            '${directory.path}/ocr_${DateTime.now().millisecondsSinceEpoch}.jpg',

          );





      await tempFile.writeAsBytes(
        bytes,
      );





      final inputImage =
          InputImage.fromFilePath(
            tempFile.path,
          );





      final result =
          await recognizer.processImage(
            inputImage,
          );





      return result.text;



    }



    finally {



      await recognizer.close();




      try {


        await tempFile?.delete();



      }

      catch(_){}



    }



  }









  OCRResult _errorResult(

    Stopwatch timer,

    String message,

  ){



    timer.stop();





    return OCRResult(



      success:
          false,



      text:
          "",



      confidence:
          0,



      usedOCR:
          false,



      usedCache:
          false,



      wasPreProcessed:
          false,



      pageCount:
          1,



      processingTime:
          timer.elapsed,



      warnings:

          [

            message,

          ],





      statistics:


          const OCRStatistics(

            totalPages:
                1,


            processedPages:
                0,


            characters:
                0,


            words:
                0,

          ),



    );


  }



}