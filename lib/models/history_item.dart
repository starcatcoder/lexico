class HistoryItem {

  final String id;

  final String title;

  final String documentType;

  final String preview;

  final DateTime date;



  HistoryItem({

    required this.id,

    required this.title,

    required this.documentType,

    required this.preview,

    required this.date,

  });





  // =====================================================
  // CONVERSÃO PARA STORAGE
  // =====================================================


  Map<String, dynamic> toMap(){

    return {

      "id": id,

      "title": title,

      "documentType": documentType,

      "preview": preview,

      "date": date.toIso8601String(),

    };

  }





  // =====================================================
  // RECUPERAR DO STORAGE
  // =====================================================


  factory HistoryItem.fromMap(
      Map<String,dynamic> map,
  ){

    return HistoryItem(

      id:
          map["id"] ?? "",


      title:
          map["title"] ?? "Sem título",


      documentType:
          map["documentType"] ?? "documento",


      preview:
          map["preview"] ?? "",


      date:
          map["date"] != null

              ? DateTime.parse(
                  map["date"],
                )

              : DateTime.now(),

    );

  }


}