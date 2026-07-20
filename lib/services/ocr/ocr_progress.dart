import 'package:flutter/foundation.dart';

import 'ocr_models.dart';



class OCRProgress extends ChangeNotifier {



  OCRStatus _status =
      OCRStatus.idle;


  int _currentPage = 0;


  int _totalPages = 0;


  double _percentage = 0;


  bool _cancelled = false;





  OCRStatus get status =>
      _status;



  int get currentPage =>
      _currentPage;



  int get totalPages =>
      _totalPages;



  double get percentage =>
      _percentage;



  bool get cancelled =>
      _cancelled;




  String get percentageText =>
      "${(_percentage * 100).round()}%";







  void start(
      int pages){

    _totalPages =
        pages.clamp(0, 9999);


    _currentPage = 0;


    _percentage = 0;


    _cancelled = false;


    _status =
        OCRStatus.preparing;


    notifyListeners();


  }









  void startProcessing(){


    if(_cancelled){

      return;

    }



    _status =
        OCRStatus.processing;


    notifyListeners();


  }









  void updatePage(
      int page){



    if(_cancelled){

      return;

    }




    _currentPage =
        page.clamp(
          0,
          _totalPages,
        );





    if(_totalPages > 0){


      _percentage =
          (_currentPage /
          _totalPages)
          .clamp(
            0.0,
            1.0,
          );


    }




    notifyListeners();


  }










  void setPreparing(){


    if(_cancelled){

      return;

    }



    _status =
        OCRStatus.preparing;



    notifyListeners();


  }









  void cancel(){


    _cancelled = true;


    _status =
        OCRStatus.cancelled;



    notifyListeners();


  }









  void complete(){


    if(_cancelled){

      return;

    }



    _percentage = 1;


    _status =
        OCRStatus.completed;



    notifyListeners();


  }









  void fail(){


    _status =
        OCRStatus.failed;



    notifyListeners();


  }










  void reset(){


    _status =
        OCRStatus.idle;


    _currentPage = 0;


    _totalPages = 0;


    _percentage = 0;


    _cancelled = false;



    notifyListeners();


  }





}