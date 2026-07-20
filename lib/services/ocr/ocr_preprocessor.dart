import 'dart:typed_data';

import 'ocr_models.dart';



class OCRPreprocessor {



  /// Processa imagem antes do OCR
  ///
  /// Objetivos V1.0:
  ///
  /// - validar imagem
  /// - garantir bytes válidos
  /// - preparar estrutura para filtros futuros
  ///
  /// Futuro:
  ///
  /// - resize inteligente
  /// - grayscale
  /// - contraste
  /// - remoção de ruído
  /// - deskew (corrigir rotação)
  /// - binarização


  Future<OCRImage> process(

    Uint8List bytes,

  )

  async {



    if(bytes.isEmpty){

      throw Exception(

        "Imagem OCR vazia",

      );

    }





    final valid =
        _validateImage(bytes);




    if(!valid){

      throw Exception(

        "Arquivo de imagem inválido",

      );

    }





    return OCRImage(

      bytes: bytes,

      width:0,

      height:0,

    );


  }







  /// Validação básica

  bool _validateImage(

      Uint8List bytes){




    /*
    
    Verifica tamanho mínimo.

    Imagens extremamente pequenas
    normalmente geram OCR ruim.

    */


    if(bytes.length < 100){

      return false;

    }



    return true;


  }








  /// Decide se deve processar imagem


  bool needsProcessing(

    Uint8List bytes,

  ){



    if(bytes.isEmpty){

      return false;

    }



    return true;


  }








  /// Retorna informações
  /// úteis para debug


  Map<String,dynamic> analyze(

    Uint8List bytes,

  ){



    return {


      "sizeBytes":
          bytes.length,


      "processable":
          needsProcessing(bytes),


    };


  }




}