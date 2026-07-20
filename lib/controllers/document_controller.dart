import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../core/document_engine/document_classifier.dart';
import '../models/document_type.dart';
import '../services/pdf_service.dart';
import '../services/ocr/ocr_service.dart';
import '../services/library_service.dart';
import '../models/library_item.dart';

// ============================================================
// SEARCH RESULT
// ============================================================

class SearchResult {
  final int paragraphIndex;
  final String preview;

  SearchResult(
    this.paragraphIndex,
    this.preview,
  );
}


// ============================================================
// READING CURSOR
// ============================================================

class ReadingCursor {

  final int page;
  final int paragraph;
  final int wordIndex;

  const ReadingCursor({
    this.page = 0,
    this.paragraph = 0,
    this.wordIndex = 0,
  });


  Map<String,dynamic> toJson(){

    return {
      "page":page,
      "paragraph":paragraph,
      "wordIndex":wordIndex,
    };

  }


  factory ReadingCursor.fromJson(Map<String,dynamic> json){

    return ReadingCursor(
      page: json["page"] ?? 0,
      paragraph: json["paragraph"] ?? 0,
      wordIndex: json["wordIndex"] ?? 0,
    );

  }

}


// ============================================================
// DOCUMENT SECTION / TOC
// ============================================================

class DocumentSection {

  final String title;
  final int paragraphIndex;

  DocumentSection({
    required this.title,
    required this.paragraphIndex,
  });

}


// ============================================================
// FAVORITES
// ============================================================

class FavoriteParagraph {

  final int index;
  final DateTime created;


  FavoriteParagraph({
    required this.index,
    required this.created,
  });


  Map<String,dynamic> toJson(){

    return {
      "index":index,
      "created":created.toIso8601String(),
    };

  }


  factory FavoriteParagraph.fromJson(Map<String,dynamic> json){

    return FavoriteParagraph(
      index: json["index"] ?? 0,
      created:
          DateTime.tryParse(
            json["created"] ?? "",
          ) ??
          DateTime.now(),
    );

  }

}



// ============================================================
// DOCUMENT METADATA
// ============================================================

class DocumentMetadata {


  final String id;

  final int wordCount;
  final int sentenceCount;
  final int paragraphCount;
  final int chapterCount;
  final int pages;


  final String? fileName;

  final String language;


  final double readabilityScore;

  final double readingTimeMinutes;


  final bool isScanned;


  final String? title;
  final String? author;
  final String? subject;


  final DocumentType type;



  DocumentMetadata({

    required this.id,

    required this.wordCount,

    required this.sentenceCount,

    required this.paragraphCount,

    required this.chapterCount,

    required this.pages,

    required this.fileName,

    required this.language,

    required this.readabilityScore,

    required this.readingTimeMinutes,

    required this.isScanned,

    required this.type,

    this.title,

    this.author,

    this.subject,

  });

}


// ============================================================
// PARSED DOCUMENT
// ============================================================

class ParsedDocument {


  final String id;

  final String text;


  final List<String> paragraphs;


  final List<String> words;


  final List<DocumentSection> toc;


  final DocumentMetadata metadata;


  final List<PdfPageData> pages;



  ParsedDocument({

    required this.id,

    required this.text,

    required this.paragraphs,

    required this.words,

    required this.toc,

    required this.metadata,

    required this.pages,

  });


}


// ============================================================
// REQUESTS PARA ISOLATE
// ============================================================

class DocumentParseRequest {


  final String id;

  final String text;

  final List<PdfPageData> pages;

  final Map<String,dynamic>? metadata;



  DocumentParseRequest({

    required this.id,

    required this.text,

    this.pages = const [],

    this.metadata,

  });

}



// ============================================================
// DOCUMENT PARSER
// ============================================================

class DocumentParser {



static ParsedDocument parseRequest(
    DocumentParseRequest request
){

  DocumentMetadata? metadata;


  if(request.metadata != null){

    final m=request.metadata!;


    metadata=DocumentMetadata(

      id:m["id"] ?? request.id,

      wordCount:m["wordCount"] ?? 0,

      sentenceCount:m["sentenceCount"] ?? 0,

      paragraphCount:m["paragraphCount"] ?? 0,

      chapterCount:m["chapterCount"] ?? 0,

      pages:m["pages"] ?? 0,


      fileName:m["fileName"],


      language:m["language"] ?? "pt-BR",


      readabilityScore:m["readabilityScore"] ?? .5,


      readingTimeMinutes:m["readingTimeMinutes"] ?? 0,


      isScanned:m["isScanned"] ?? false,


      title:m["title"],

      author:m["author"],

      subject:m["subject"],


      type:
      DocumentType.values[
        m["typeIndex"] ?? 0
      ],

    );

  }



  return parse(
    request.id,
    request.text,
    pages:request.pages,
    externalMetadata:metadata,
  );

}





static ParsedDocument parse(
    String id,
    String text,
    {
      List<PdfPageData>? pages,
      DocumentMetadata? externalMetadata,
    }
){


final clean =
_fixJoinedWords(
_cleanPdfText(text)
);



final paragraphs =
clean
.split(
RegExp(
r'\n\s*\n'
)
)
.map(
(e)=>e.trim()
)
.where(
(e)=>e.isNotEmpty
)
.toList();



final words =
clean
.split(
RegExp(
r'\s+'
)
)
.where(
(e)=>e.trim().isNotEmpty
)
.toList();



final sentenceCount =
clean
.split(
RegExp(
r'[.!?]+'
)
)
.where(
(e)=>e.trim().isNotEmpty
)
.length;



final toc=<DocumentSection>[];



for(int i=0;i<paragraphs.length;i++){

if(
_isHeading(
paragraphs[i]
)
){

toc.add(
DocumentSection(
title: paragraphs[i],
paragraphIndex:i,
)
);

}

}



final type =
externalMetadata?.type ??
DocumentClassifier.classify(clean);



final metadata=
DocumentMetadata(

id:id,

wordCount:words.length,

sentenceCount:sentenceCount,

paragraphCount:paragraphs.length,

chapterCount:
toc.where(
(e)=>_isChapter(e.title)
).length,

pages:
externalMetadata?.pages ??
pages?.length ??
0,


fileName:
externalMetadata?.fileName,


language:
externalMetadata?.language ??
"pt-BR",


readabilityScore:
_calculateReadability(
words.length,
sentenceCount,
),


readingTimeMinutes:
words.length / 160,


isScanned:
externalMetadata?.isScanned ??
false,


title:
externalMetadata?.title,


author:
externalMetadata?.author,


subject:
externalMetadata?.subject,


type:type,


);



return ParsedDocument(

id:id,

text:clean,

paragraphs:paragraphs,

words:words,

toc:toc,

metadata:metadata,

pages:pages ?? [],

);


}


// ============================================================
// LIMPEZA DO TEXTO PDF
// ============================================================

static String _cleanPdfText(String text) {

  var value = text;


  value = value
      .replaceAll('ﬁ','fi')
      .replaceAll('ﬂ','fl')
      .replaceAll('ﬀ','ff')
      .replaceAll('ﬃ','ffi')
      .replaceAll('ﬄ','ffl');



  value = value.replaceAll(
    RegExp(
      r'[\u0000-\u001F]',
    ),
    '',
  );



  // remove quebra de palavra em PDF
  value = value.replaceAll(
    RegExp(
      r'([a-zA-ZÀ-ÿ])-\s*\n\s*([a-zA-ZÀ-ÿ])',
    ),
    r'$1$2',
  );



  // junta linhas quebradas
  value = value.replaceAll(
    RegExp(
      r'(?<=[a-záéíóúàèìòùãõâêîôûç])\n(?=[a-záéíóúàèìòùãõâêîôûç])',
    ),
    ' ',
  );



  value=value.replaceAll(
    RegExp(r' {2,}'),
    ' ',
  );


  value=value.replaceAll(
    RegExp(r'\n{3,}'),
    '\n\n',
  );


  return value.trim();

}




static String _fixJoinedWords(String text){

return text.replaceAllMapped(
RegExp(
r'([a-z])([A-Z])'
),
(match){

return
"${match.group(1)} ${match.group(2)}";

},
);

}




static bool _isChapter(String text){

return RegExp(
r'^(cap[ií]tulo|chapter|parte|\d+\.)',
caseSensitive:false,
)
.hasMatch(
text.trim()
);

}



static bool _isHeading(String text){

final value=text.trim();

final words=value.split(' ');



if(value.isEmpty) {
return false;
}



return
value.length < 120 &&
words.isNotEmpty &&
words.length <=12 &&
(
value==value.toUpperCase()
||
RegExp(r'^\d').hasMatch(value)
||
_isChapter(value)
);

}




static double _calculateReadability(
int words,
int sentences
){

if(words==0 || sentences==0){
return .5;
}


final average=
words / sentences;


return
(1-(average/45))
.clamp(.1,1.0)
.toDouble();

}


}



// ============================================================
// DOCUMENT CONTROLLER
// ============================================================


class DocumentController extends ChangeNotifier {



ParsedDocument? _document;


String? _documentId;


String? _fileName;


String? _filePath;



bool _loading=false;


String? _errorMessage;


int _operation=0;



int _currentPage=0;


int _currentParagraph=0;


int _currentWordIndex=0;


int _secondsRead=0;



Timer? _saveTimer;



final Map<String,List<FavoriteParagraph>>
_favorites={};




// ============================================================
// GETTERS
// ============================================================


ParsedDocument? get document =>
_document;



bool get hasDocument =>
_document!=null;



bool get isLoading =>
_loading;



String? get fileName =>
_fileName;



String? get errorMessage =>
_errorMessage;



String get documentText =>
_document?.text ?? "";



List<String> get paragraphs =>
_document?.paragraphs ?? [];



List<String> get words =>
_document?.words ?? [];



List<PdfPageData> get pages =>
_document?.pages ?? [];



DocumentMetadata? get metadata =>
_document?.metadata;



int get currentPage =>
_currentPage;



int get currentWordIndex =>
_currentWordIndex;



ReadingCursor get cursor{


return ReadingCursor(

page:_currentPage,

paragraph:_currentParagraph,

wordIndex:_currentWordIndex,

);


}




double get readingProgress{


if(_document==null){
return 0;
}


if(words.isEmpty){
return 0;
}


return
(_currentWordIndex / words.length)
.clamp(0,1)
.toDouble();


}




// ============================================================
// INIT
// ============================================================


Future<void> init() async {


await _loadFavorites();


await _restoreLastDocument();


notifyListeners();


}





// ============================================================
// LOAD TEXTO
// ============================================================


Future<void> loadText(
String text
) async {



if(text.trim().isEmpty){

_errorMessage="Texto vazio.";

notifyListeners();

return;

}



_startLoading();



final op=_operation;


try{


final id=
const Uuid().v4();



final result=
await compute(
_parseTextIsolate,
DocumentParseRequest(
id:id,
text:text,
),
);



if(op!=_operation){
return;
}



_document=
result;



_documentId=id;


_fileName=
"texto_importado";



_filePath=null;



_currentPage=0;

_currentParagraph=0;

_currentWordIndex=0;



await _saveLastDocument();



_errorMessage=null;



}catch(e){


debugPrint(
"Erro texto $e"
);


_errorMessage=
"Falha ao processar texto.";


_document=null;



}

finally{


_finishLoading(op);


}



}





static ParsedDocument _parseTextIsolate(
DocumentParseRequest request
){

return DocumentParser.parseRequest(request);

}






// ============================================================
// LOAD PDF COM OCR REAL
// ============================================================


Future<void> loadPdf(
PdfImportResult pdf,
) async {

  _startLoading();

  final op = _operation;

  try {
    String text = pdf.text.trim();

    // Tratamento seguro para o caminho do arquivo
    final String resolvedFilePath = pdf.fileName ?? "";

    // OCR REAL
    if (
      text.isEmpty &&
      pdf.isScanned
    ) {
      final ocr = OCRService();
      text = await ocr.extractText(
        resolvedFilePath,
      );
    }

    if (text.trim().isEmpty) {
      _errorMessage = "PDF sem texto legível.";
      notifyListeners();
      return;
    }

    final id = const Uuid().v4();

    final result = await compute(
      _parsePdfIsolate,
      DocumentParseRequest(
        id: id,
        text: text,
        pages: pdf.pageData,
        metadata: {
          "id": id,
          "fileName": pdf.fileName,
          "pages": pdf.pages,
          "isScanned": pdf.isScanned,
          "title": pdf.metadata.title,
          "author": pdf.metadata.author,
          "subject": pdf.metadata.subject,
          "typeIndex": pdf.type.index,
        },
      ),
    );

    if (op != _operation) {
      return;
    }

    _document = result;
    _documentId = id;
    _fileName = pdf.fileName;
    _filePath = resolvedFilePath;

    _currentPage = 0;
    _currentParagraph = 0;
    _currentWordIndex = 0;

    await _saveLastDocument();
    await _saveLibrary(pdf, resolvedFilePath);

    _errorMessage = null;
  } catch (e) {
    debugPrint("Erro PDF $e");
    _document = null;
    _errorMessage = "Não foi possível abrir PDF.";
  } finally {
    _finishLoading(op);
  }

}







static ParsedDocument _parsePdfIsolate(
DocumentParseRequest request
){

return DocumentParser.parseRequest(request);

}


// ============================================================
// FAVORITOS
// ============================================================


bool isFavorite(int paragraphIndex){

final key=_documentId ?? _fileName;


if(key==null){
return false;
}


return
_favorites[key]?.any(
(e)=>e.index==paragraphIndex,
)
??
false;

}




Future<void> toggleFavorite(
int paragraphIndex
) async{


final key=_documentId ?? _fileName;


if(key==null){
return;
}



final list=
_favorites.putIfAbsent(
key,
()=>[],
);



final index=
list.indexWhere(
(e)=>e.index==paragraphIndex,
);



if(index>=0){

list.removeAt(index);

}
else{

list.add(
FavoriteParagraph(
index:paragraphIndex,
created:DateTime.now(),
),
);

}



await _saveFavorites();


notifyListeners();


}





Future<void> _loadFavorites() async{


try{


final prefs=
await SharedPreferences.getInstance();



final data=
prefs.getString(
"document_favorites",
);



if(data==null){
return;
}



final decoded=jsonDecode(data);



if(decoded is Map){



decoded.forEach(
(key,value){



if(value is List){



_favorites[key.toString()]=
value
.whereType<Map>()
.map(
(e)=>
FavoriteParagraph.fromJson(
Map<String,dynamic>.from(e),
),
)
.toList();



}



},
);



}



}
catch(e){

debugPrint(
"Erro favoritos $e"
);

}


}





Future<void> _saveFavorites() async{


try{


final prefs=
await SharedPreferences.getInstance();



final data=
_favorites.map(
(key,value)=>MapEntry(

key,

value
.map(
(e)=>e.toJson()
)
.toList(),

),
);



await prefs.setString(
"document_favorites",
jsonEncode(data),
);



}
catch(e){

debugPrint(
"Erro salvar favoritos $e"
);

}


}




// ============================================================
// PROGRESSO DE LEITURA KINDLE STYLE
// ============================================================


Future<void> saveReadingProgress() async{


final key=
_documentId ??
_fileName;



if(key==null){
return;
}



try{


final prefs=
await SharedPreferences.getInstance();



await prefs.setString(

"reading_progress_$key",

jsonEncode({

"page":_currentPage,

"paragraph":_currentParagraph,

"wordIndex":_currentWordIndex,

"seconds":_secondsRead,

"updated":
DateTime.now()
.toIso8601String(),

})

);



}
catch(e){

debugPrint(
"Erro progresso $e"
);

}


}




Future<void> _loadReadingProgress() async{


final key=
_documentId ??
_fileName;



if(key==null){
return;
}



try{


final prefs=
await SharedPreferences.getInstance();



final data=
prefs.getString(
"reading_progress_$key"
);



if(data==null){
return;
}



final json=
jsonDecode(data);



_currentPage=
json["page"] ?? 0;



_currentParagraph=
json["paragraph"] ?? 0;



_currentWordIndex=
json["wordIndex"] ?? 0;



_secondsRead=
json["seconds"] ?? 0;



}
catch(e){

debugPrint(
"Erro carregar progresso $e"
);

}



}





// ============================================================
// ÚLTIMO DOCUMENTO
// ============================================================


Future<void> _saveLastDocument() async{


try{


final prefs=
await SharedPreferences.getInstance();



await prefs.setString(

"last_document",

jsonEncode({

"documentId":_documentId,

"fileName":_fileName,

"filePath":_filePath,

"page":_currentPage,

"wordIndex":_currentWordIndex,

})

);



}
catch(e){

debugPrint(
"Erro último documento $e"
);

}



}




Future<void> _restoreLastDocument() async{


try{


final prefs=
await SharedPreferences.getInstance();



final data=
prefs.getString(
"last_document"
);



if(data==null){
return;
}



final json=
jsonDecode(data);



_documentId=
json["documentId"];



_fileName=
json["fileName"];



_filePath=
json["filePath"];



_currentPage=
json["page"] ?? 0;



_currentWordIndex=
json["wordIndex"] ?? 0;



await _loadReadingProgress();



}
catch(e){

debugPrint(
"Erro restore $e"
);

}


}





// ============================================================
// CONTROLE DE LEITURA
// ============================================================


Future<void> setPage(
int page
) async{


if(_document==null){
return;
}



final max=
pages.isNotEmpty
?
pages.length-1
:
paragraphs.length-1;



_currentPage=
page.clamp(
0,
max,
);



await saveReadingProgress();


notifyListeners();


}







void setParagraph(
int paragraph
){

_currentParagraph=
paragraph;



notifyListeners();


}





void setReadingPosition(
int wordIndex
){


_currentWordIndex=
wordIndex;



notifyListeners();



_saveTimer?.cancel();



_saveTimer=
Timer(
const Duration(seconds:3),

(){

saveReadingProgress();

},

);


}




void addReadingTime(
int seconds
){

_secondsRead += seconds;


}





// ============================================================
// BUSCA
// ============================================================


List<SearchResult> search(
String query
){


if(_document==null ||
query.trim().isEmpty){

return [];

}



final q=
_normalize(query);



final results=<SearchResult>[];



for(
int i=0;
i<paragraphs.length;
i++
){


final p=
paragraphs[i];



if(
_normalize(p)
.contains(q)
){



results.add(
SearchResult(

i,

p.length>120
?
"${p.substring(0,120)}..."
:
p,

),
);



}



}



return results;


}





String _normalize(String text){

return text
.toLowerCase()
.replaceAll(
RegExp(r'[áàâãä]'),
'a'
)
.replaceAll(
RegExp(r'[éèêë]'),
'e'
)
.replaceAll(
RegExp(r'[íìîï]'),
'i'
)
.replaceAll(
RegExp(r'[óòôõö]'),
'o'
)
.replaceAll(
RegExp(r'[úùûü]'),
'u'
)
.replaceAll(
'ç',
'c'
);

}



// ============================================================
// LIBRARY
// ============================================================


Future<void> _saveLibrary(
PdfImportResult pdf,
String filePath,
) async{


try{


final service=
LibraryService();



final item=
LibraryItem(

id:_documentId ??
const Uuid().v4(),

title:pdf.fileName ?? "Documento sem título",

filePath:filePath,

previewText:
documentText.length>300
?
documentText.substring(0,300)
:
documentText,

importedAt:
DateTime.now(),

lastOpened:
DateTime.now(),

progress:0,

wordCount:
metadata?.wordCount ?? 0,

estimatedMinutes:
metadata?.readingTimeMinutes.round() ?? 0,

documentType:
metadata?.type.name ?? "unknown",

author:
metadata?.author ??
"Desconhecido",

currentWordIndex:0,

pageCount:
pdf.pages,

);



await service.addDocument(item);



}
catch(e){

debugPrint(
"Erro biblioteca $e"
);

}


}





// ============================================================
// LOADING CONTROL
// ============================================================


void _startLoading(){

_operation++;

_loading=true;

_errorMessage=null;


notifyListeners();

}





void _finishLoading(int operation){

if(operation==_operation){

_loading=false;

notifyListeners();

}


}




void clearDocument(){


_operation++;


_document=null;


_documentId=null;


_fileName=null;


_filePath=null;


_currentPage=0;


_currentParagraph=0;


_currentWordIndex=0;


_errorMessage=null;



notifyListeners();


}





@override
void dispose(){

_saveTimer?.cancel();

super.dispose();

}



}