import 'dart:typed_data';


/// Estados OCR
enum OCRStatus {
  idle,
  preparing,
  processing,
  completed,
  cancelled,
  failed,
}




class OCRResult {


  final bool success;

  final String text;

  final double confidence;

  final bool usedOCR;

  final bool usedCache;

  final bool wasPreProcessed;

  final int pageCount;

  final Duration processingTime;

  final List<String> warnings;

  final OCRStatistics statistics;

  final List<OCRPageResult> pages;



  const OCRResult({

    required this.success,

    required this.text,

    required this.confidence,

    required this.usedOCR,

    required this.usedCache,

    required this.wasPreProcessed,

    required this.pageCount,

    required this.processingTime,

    required this.warnings,

    required this.statistics,

    this.pages = const [],

  });







  factory OCRResult.empty(){

    return OCRResult(

      success:false,

      text:"",

      confidence:0,

      usedOCR:false,

      usedCache:false,

      wasPreProcessed:false,

      pageCount:0,

      processingTime:
          Duration.zero,

      warnings:
          const [],

      statistics:
          OCRStatistics.empty(),

    );

  }







  Map<String,dynamic> toJson(){


    return {


      "success":
          success,


      "text":
          text,


      "confidence":
          confidence,


      "usedOCR":
          usedOCR,


      "usedCache":
          usedCache,


      "wasPreProcessed":
          wasPreProcessed,


      "pageCount":
          pageCount,


      "processingTime":
          processingTime.inMilliseconds,


      "warnings":
          warnings,


      "statistics":
          statistics.toJson(),


      "pages":
          pages
          .map(
            (e)=>e.toJson()
          )
          .toList(),


    };


  }







  factory OCRResult.fromJson(
      Map<String,dynamic> json){

    return OCRResult(


      success:
          json["success"] ?? false,


      text:
          json["text"] ?? "",


      confidence:
          (json["confidence"] ?? 0)
          .toDouble(),


      usedOCR:
          json["usedOCR"] ?? false,


      usedCache:
          json["usedCache"] ?? false,


      wasPreProcessed:
          json["wasPreProcessed"] ?? false,


      pageCount:
          json["pageCount"] ?? 0,


      processingTime:

          Duration(

            milliseconds:
            json["processingTime"] ?? 0,

          ),


      warnings:

          List<String>.from(
            json["warnings"] ?? [],
          ),



      statistics:

          OCRStatistics.fromJson(

            json["statistics"] ?? {},

          ),



      pages:

          (json["pages"] ?? [])

          .map<OCRPageResult>(

            (e)=>
            OCRPageResult.fromJson(e),

          )

          .toList(),


    );


  }








  OCRResult copyWith({

    bool? success,

    String? text,

    double? confidence,

    bool? usedOCR,

    bool? usedCache,

    bool? wasPreProcessed,

    int? pageCount,

    Duration? processingTime,

    List<String>? warnings,

    OCRStatistics? statistics,

    List<OCRPageResult>? pages,

  }){


    return OCRResult(


      success:
          success ?? this.success,


      text:
          text ?? this.text,


      confidence:
          confidence ?? this.confidence,


      usedOCR:
          usedOCR ?? this.usedOCR,


      usedCache:
          usedCache ?? this.usedCache,


      wasPreProcessed:
          wasPreProcessed ??
          this.wasPreProcessed,


      pageCount:
          pageCount ?? this.pageCount,


      processingTime:
          processingTime ??
          this.processingTime,


      warnings:
          warnings ??
          this.warnings,


      statistics:
          statistics ??
          this.statistics,


      pages:
          pages ??
          this.pages,


    );


  }


}









class OCRPageResult {


final int pageNumber;

final String text;

final double confidence;



const OCRPageResult({

required this.pageNumber,

required this.text,

required this.confidence,

});




Map<String,dynamic> toJson(){

return {


"pageNumber":
pageNumber,


"text":
text,


"confidence":
confidence,


};


}





factory OCRPageResult.fromJson(
Map<String,dynamic> json){


return OCRPageResult(

pageNumber:
json["pageNumber"] ?? 0,


text:
json["text"] ?? "",


confidence:
(json["confidence"] ?? 0)
.toDouble(),


);


}



}










class OCRStatistics {


final int totalPages;

final int processedPages;

final int characters;

final int words;



const OCRStatistics({

required this.totalPages,

required this.processedPages,

required this.characters,

required this.words,

});





factory OCRStatistics.empty(){

return const OCRStatistics(

totalPages:0,

processedPages:0,

characters:0,

words:0,

);

}





Map<String,dynamic> toJson(){

return {


"totalPages":
totalPages,


"processedPages":
processedPages,


"characters":
characters,


"words":
words,


};


}





factory OCRStatistics.fromJson(
Map<String,dynamic> json){

return OCRStatistics(

totalPages:
json["totalPages"] ?? 0,


processedPages:
json["processedPages"] ?? 0,


characters:
json["characters"] ?? 0,


words:
json["words"] ?? 0,


);


}



}







class OCRImage {


final Uint8List bytes;

final int width;

final int height;



const OCRImage({

required this.bytes,

required this.width,

required this.height,

});


}