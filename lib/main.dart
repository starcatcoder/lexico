import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';


// MODELS
import 'models/library_item.dart';
import 'models/favorite_item.dart';


// CONTROLLERS
import 'controllers/document_controller.dart';
import 'controllers/progress_controller.dart';
import 'controllers/reader_settings_controller.dart';
import 'controllers/reading_session_controller.dart';
import 'controllers/tts_controller.dart';


// SCREENS
import 'screens/home_screen.dart';
import 'screens/reader_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/history_screen.dart';


// SERVICES
import 'services/storage_service.dart';



Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();


  await _initializeHive();


  _setupErrorHandling();


  await _initializeDesktop();


  runApp(
    const FocusReadyAppRoot(),
  );

}




Future<void> _initializeHive() async {


  await Hive.initFlutter();


  if(!Hive.isAdapterRegistered(0)){

    Hive.registerAdapter(
      LibraryItemAdapter(),
    );

  }


  if(!Hive.isAdapterRegistered(1)){

    Hive.registerAdapter(
      FavoriteItemAdapter(),
    );

  }


  await StorageService.init();

}




void _setupErrorHandling(){


  FlutterError.onError =
      (FlutterErrorDetails details){

    FlutterError.presentError(
      details,
    );


    debugPrint(
      "Flutter Error: ${details.exception}",
    );

  };



  PlatformDispatcher.instance.onError =
      (
        Object error,
        StackTrace stack,
      ){

    debugPrint(
      "Platform Error: $error",
    );


    debugPrint(
      stack.toString(),
    );


    return true;

  };

}





Future<void> _initializeDesktop() async {


  if(
    !kIsWeb &&
    (
      Platform.isWindows ||
      Platform.isLinux ||
      Platform.isMacOS
    )
  ){


    await windowManager.ensureInitialized();



    const options =
        WindowOptions(

      size:
          Size(
            1400,
            900,
          ),


      minimumSize:
          Size(
            1100,
            720,
          ),


      center:
          true,


      title:
          "FocusReady - Leitura Assistiva",

    );



    await windowManager.waitUntilReadyToShow(

      options,

      () async {

        await windowManager.show();

        await windowManager.focus();

      },

    );

  }


}









class FocusReadyAppRoot extends StatelessWidget {


  const FocusReadyAppRoot({
    super.key,
  });



  @override
  Widget build(BuildContext context){


    return MultiProvider(

      providers: [


        ChangeNotifierProvider(

          create: (_) =>
              ProgressController()
                ..init(),

        ),



        ChangeNotifierProvider(

          create: (_) =>
              ReadingSessionController(),

        ),



        ChangeNotifierProvider(

          create: (_) =>
              ReaderSettingsController(),

        ),



        ChangeNotifierProvider(

          create: (_) =>
              DocumentController(),

        ),




        ChangeNotifierProvider(

          create: (context)=>

              TtsController(

                readingController:
                    context.read<
                        ReadingSessionController>(),

              ),

        ),


      ],


      child:
          const FocusReadyApp(),


    );

  }

}









class FocusReadyApp extends StatelessWidget {


  const FocusReadyApp({
    super.key,
  });



  @override
  Widget build(BuildContext context){


    final settings =
        context.watch<
            ReaderSettingsController>()
        .settings;




    return MaterialApp(


      debugShowCheckedModeBanner:
          false,


      title:
          "FocusReady",




      themeMode:

          settings.darkMode

              ? ThemeMode.dark

              : ThemeMode.light,






      theme:
          ThemeData(


        useMaterial3:
            true,


        brightness:
            Brightness.light,


        fontFamily:
            settings.fontFamily,



        colorSchemeSeed:
            settings.accentColor,


        scaffoldBackgroundColor:
            const Color(
              0xFFF8F7F4,
            ),


        visualDensity:
            VisualDensity.standard,


      ),






      darkTheme:
          ThemeData(


        useMaterial3:
            true,


        brightness:
            Brightness.dark,


        fontFamily:
            settings.fontFamily,


        colorSchemeSeed:
            settings.accentColor,


        scaffoldBackgroundColor:
            settings.darkBackground,


      ),







      builder:
          (context, child){


        return MediaQuery(

          data:
              MediaQuery.of(context)
                  .copyWith(

            textScaler:
                const TextScaler.linear(
                  1.0,
                ),

          ),


          child:
              child!,


        );

      },





      initialRoute:
          "/",



      routes: {


        "/":
            (_) =>
                const HomeScreen(),


        "/reader":
            (_) =>
                const ReaderScreen(),


        "/favorites":
            (_) =>
                const FavoritesScreen(),


        "/history":
            (_) =>
                const HistoryScreen(),


      },


    );

  }

}