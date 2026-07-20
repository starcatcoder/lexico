import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'reading_session_controller.dart';

class TtsController extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();

  final ReadingSessionController readingController;


  bool _isPlaying = false;
  bool _isPaused = false;
  bool _isInitialized = false;


  double _rate = 0.5;


  final double _pitch = 1.0;
  final double _volume = 1.0;
  final String _language = 'pt-BR';


  String _currentText = '';

  List<String> _wordsList = [];

  int _currentWordIndex = 0;



  TtsController({
    required this.readingController,
  });



  bool get isPlaying => _isPlaying;

  bool get isPaused => _isPaused;

  int get currentWordIndex => _currentWordIndex;



  String get currentWord {

    if (_wordsList.isEmpty) {
      return '';
    }


    if (_currentWordIndex < 0 ||
        _currentWordIndex >= _wordsList.length) {
      return '';
    }


    return _wordsList[_currentWordIndex];
  }






  Future<void> init() async {

    if (_isInitialized) {
      return;
    }



    await _tts.setLanguage(_language);

    await _tts.setPitch(_pitch);

    await _tts.setVolume(_volume);

    await _tts.setSpeechRate(_rate);

    await _tts.awaitSpeakCompletion(true);



    _tts.setStartHandler(() {

      _isPlaying = true;

      _isPaused = false;

      notifyListeners();

    });





    _tts.setProgressHandler(
      (
        String text,
        int start,
        int end,
        String word,
      ) {


      if(word.trim().isEmpty) {
        return;
      }



      final index = _findWordIndex(
        word,
        start,
      );



      if(index >= 0 &&
          index < _wordsList.length) {


        _currentWordIndex = index;


        readingController.syncWord(
          index,
        );


        notifyListeners();

      }

    });






    _tts.setCompletionHandler(() {


      _isPlaying = false;

      _isPaused = false;



      if(_wordsList.isNotEmpty) {


        _currentWordIndex =
            _wordsList.length - 1;


        readingController.syncWord(
          _currentWordIndex,
        );

      }



      notifyListeners();

    });







    _tts.setErrorHandler((message) {


      _isPlaying = false;

      _isPaused = false;


      notifyListeners();

    });




    _isInitialized = true;

  }








  int _findWordIndex(
      String word,
      int start,
      ) {


    if(_wordsList.isEmpty) {
      return -1;
    }



    final safeStart =
        start.clamp(
          0,
          _currentText.length,
        );



    final wordsBefore =
        _currentText
            .substring(
          0,
          safeStart,
        )
            .split(RegExp(r'\s+'))
            .where(
              (e)=>e.isNotEmpty,
        )
            .length;



    if(wordsBefore < _wordsList.length) {

      return wordsBefore;

    }




    return _wordsList.indexWhere(
          (item)=>
      item.toLowerCase()
          ==
          word.toLowerCase(),
    );

  }








  Future<void> speak(
      String text,
      ) async {


    if(text.trim().isEmpty) {
      return;
    }



    if(!_isInitialized) {

      await init();

    }



    await _tts.stop();



    _currentText = text;



    _wordsList =
        text
            .split(RegExp(r'\s+'))
            .where(
              (e)=>e.trim().isNotEmpty,
        )
            .toList();



    _currentWordIndex = 0;



    readingController.syncWord(0);



    await _tts.speak(
      _currentText,
    );

  }









  Future<void> pause() async {


    try {

      await _tts.pause();

    } catch (_) {

      await _tts.stop();

    }



    _isPlaying = false;

    _isPaused = true;



    notifyListeners();

  }









  Future<void> resume() async {


    if(_wordsList.isEmpty) {


      if(readingController.fullText.isEmpty) {

        return;

      }



      await speak(
        readingController.fullText,
      );


      return;

    }






    if(_currentWordIndex >=
        _wordsList.length) {

      return;

    }





    final remainingText =
        _wordsList
            .skip(_currentWordIndex)
            .join(' ');





    if(remainingText.trim().isEmpty) {

      return;

    }





    _isPlaying = true;

    _isPaused = false;



    notifyListeners();





    await _tts.speak(
      remainingText,
    );

  }









  Future<void> togglePlayPause() async {


    if(_isPlaying) {

      await pause();

    } else {

      await resume();

    }

  }









  Future<void> stop() async {


    await _tts.stop();



    _isPlaying = false;

    _isPaused = false;



    _currentWordIndex = 0;



    readingController.syncWord(0);



    notifyListeners();

  }









  Future<void> setRate(
      double value,
      ) async {


    _rate =
        value.clamp(
          0.2,
          2.0,
        );



    await _tts.setSpeechRate(
      _rate,
    );



    notifyListeners();

  }









  @override
  void dispose() {


    _tts.stop();


    super.dispose();

  }

}