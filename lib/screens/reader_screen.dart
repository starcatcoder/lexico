import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/reading_session_controller.dart';
import '../controllers/reader_settings_controller.dart';
import '../controllers/tts_controller.dart';

import '../widgets/bionic_text.dart';
import '../widgets/reader_settings_sheet.dart';


class ReaderScreen extends StatefulWidget {

  const ReaderScreen({
    super.key,
  });


  @override
  State<ReaderScreen> createState() =>
      _ReaderScreenState();

}



class _ReaderScreenState extends State<ReaderScreen> {


  final ScrollController _scrollController =
      ScrollController();



  @override
  void dispose() {

    _scrollController.dispose();

    super.dispose();

  }





  void _openSettings(
      BuildContext context,
  ) {


    showModalBottomSheet(

      context: context,

      isScrollControlled: true,

      backgroundColor:
          Colors.transparent,


      builder: (_) {


        return const ReaderSettingsSheet();


      },

    );


  }








  void _autoScroll(
      ReadingSessionController reading,
  ) {


    WidgetsBinding.instance
        .addPostFrameCallback((_) {


      final ctx =
          reading.activeWordKey.currentContext;



      if(ctx != null){


        Scrollable.ensureVisible(

          ctx,


          duration:
              const Duration(
                milliseconds: 350,
              ),


          curve:
              Curves.easeOut,


          alignment:
              0.35,


        );


      }


    });


  }








  Color _backgroundColor(
      ReaderSettingsController settings,
  ){


    switch(settings.preset){


      case ReaderThemePreset.oledBlack:

        return Colors.black;



      case ReaderThemePreset.forestFocus:

        return const Color(
          0xFF10241A,
        );



      case ReaderThemePreset.midnightBlue:

        return const Color(
          0xFF0F172A,
        );


    }


  }







  Color _surfaceColor(
      ReaderSettingsController settings,
  ){


    switch(settings.preset){


      case ReaderThemePreset.oledBlack:

        return const Color(
          0xFF111111,
        );



      case ReaderThemePreset.forestFocus:

        return const Color(
          0xFF183326,
        );



      case ReaderThemePreset.midnightBlue:

        return const Color(
          0xFF1E293B,
        );


    }


  }








  Color _textColor(
      ReaderSettingsController settings,
  ){


    return settings.settings.darkMode

        ? Colors.white

        : Colors.black87;


  }








  @override
  Widget build(
      BuildContext context,
  ) {



    final reading =
        context.watch<ReadingSessionController>();


    final settings =
        context.watch<ReaderSettingsController>();


    final tts =
        context.watch<TtsController>();



    _autoScroll(reading);





    final hasText =
        reading.fullText
            .trim()
            .isNotEmpty;





    return Scaffold(



      backgroundColor:
          settings.settings.darkMode

              ? _backgroundColor(settings)

              : const Color(
                  0xFFF8F7F4,
                ),




      appBar:
          AppBar(


        backgroundColor:
            Colors.transparent,


        elevation:
            0,


        centerTitle:
            true,


        title:
            Text(

              "Leitura",

              style:
                  TextStyle(

                color:
                    _textColor(settings),

                fontWeight:
                    FontWeight.bold,

              ),

            ),





        actions: [



          IconButton(

            icon:
                const Icon(
                  Icons.text_fields,
                ),


            onPressed: () {

              _openSettings(
                context,
              );

            },

          ),




          IconButton(

            icon:
                const Icon(
                  Icons.settings,
                ),


            onPressed: () {

              _openSettings(
                context,
              );

            },

          ),


        ],


      ),







      body:
          Column(


        children: [



          Expanded(


            child:
                Stack(


              children: [


                Center(


                  child:
                      ConstrainedBox(


                    constraints:
                        BoxConstraints(


                      maxWidth:
                          settings
                              .settings
                              .contentWidth,


                    ),




                    child:
                        SingleChildScrollView(


                      controller:
                          _scrollController,



                      padding:
                          const EdgeInsets.all(
                            32,
                          ),



                      child:

                          hasText

                              ? BionicText(


                                  text:
                                      reading.fullText,


                                  activeWordIndex:
                                      reading.currentIndex,


                                  activeWordKey:
                                      reading.activeWordKey,


                                  fontSize:
                                      settings.settings.fontSize,


                                  lineHeight:
                                      settings.settings.lineHeight,


                                  letterSpacing:
                                      settings.settings.letterSpacing,


                                  intensity:
                                      settings.settings.bionicIntensity,


                                  fontFamily:
                                      settings.settings.fontFamily,


                                )


                              : _emptyState(
                                  settings,
                                ),



                    ),


                  ),


                ),
                
                // =====================================================
                // RÉGUA DE LEITURA
                // =====================================================

                if (settings.settings.rulerEnabled)

                  IgnorePointer(

                    child: Center(

                      child: Container(

                        height:
                            settings.settings.rulerHeight,


                        margin:
                            const EdgeInsets.symmetric(
                              horizontal: 20,
                            ),


                        decoration:
                            BoxDecoration(

                          color:
                              Colors.yellow.withValues(
                                alpha:
                                    settings.settings.rulerOpacity,
                              ),


                          borderRadius:
                              BorderRadius.circular(
                                14,
                              ),


                          border:
                              Border.all(

                            color:
                                Colors.white.withValues(
                                  alpha: 0.25,
                                ),

                            width:
                                1,

                          ),

                        ),

                      ),

                    ),

                  ),


              ],

            ),

          ),




          // =====================================================
          // CONTROLE DE LEITURA
          // =====================================================


          Container(

            padding:
                const EdgeInsets.symmetric(

              horizontal:
                  24,

              vertical:
                  18,

            ),


            decoration:
                BoxDecoration(

              color:
                  settings.settings.darkMode

                      ? _surfaceColor(settings)

                      : Colors.white,


              borderRadius:
                  const BorderRadius.vertical(

                top:
                    Radius.circular(
                      28,
                    ),

              ),


              boxShadow: [

                BoxShadow(

                  color:
                      Colors.black.withValues(
                        alpha:
                            0.08,
                      ),

                  blurRadius:
                      20,


                  offset:
                      const Offset(
                        0,
                        -4,
                      ),

                ),

              ],

            ),



            child:
                Column(

              children: [



                LinearProgressIndicator(


                  value:
                      reading.progress,


                  minHeight:
                      8,


                  borderRadius:
                      BorderRadius.circular(
                        10,
                      ),


                ),




                const SizedBox(
                  height:
                      12,
                ),





                Row(

                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,


                  children: [


                    Text(

                      "${reading.progressPercent}%",


                      style:
                          TextStyle(

                        color:
                            _textColor(settings),

                        fontWeight:
                            FontWeight.bold,

                      ),

                    ),





                    Text(

                      "Palavra ${tts.currentWordIndex + 1}",


                      style:
                          TextStyle(

                        color:
                            _textColor(settings),

                      ),

                    ),



                  ],

                ),





                const SizedBox(
                  height:
                      14,
                ),







                Row(

                  mainAxisAlignment:
                      MainAxisAlignment.center,


                  children: [



                    IconButton(

                      icon:
                          const Icon(
                            Icons.skip_previous_rounded,
                          ),


                      iconSize:
                          32,


                      onPressed:
                          reading.previous,


                    ),






                    Container(

                      decoration:
                          BoxDecoration(

                        shape:
                            BoxShape.circle,


                        color:
                            Theme.of(context)
                                .colorScheme
                                .primary,

                      ),


                      child:
                          IconButton(

                        icon:

                            Icon(

                          tts.isPlaying

                              ? Icons.pause_rounded

                              : Icons.play_arrow_rounded,

                          color:
                              Colors.white,

                        ),



                        iconSize:
                            38,



                        onPressed: () async {


                          if(
                            reading.fullText
                                .trim()
                                .isEmpty
                          ){

                            return;

                          }



                          await tts
                              .togglePlayPause();



                        },

                      ),

                    ),








                    IconButton(

                      icon:
                          const Icon(
                            Icons.stop_rounded,
                          ),


                      iconSize:
                          32,


                      onPressed:
                          tts.stop,


                    ),







                    IconButton(

                      icon:
                          const Icon(
                            Icons.skip_next_rounded,
                          ),


                      iconSize:
                          32,


                      onPressed:
                          reading.next,


                    ),




                  ],

                ),



              ],

            ),

          ),



        ],


      ),


    );


  }






  Widget _emptyState(

      ReaderSettingsController settings,

  ){



    return Center(

      child:
          Padding(

        padding:
            const EdgeInsets.all(
              40,
            ),



        child:
            Text(

          "Nenhum documento carregado.\n\nImporte um PDF ou cole um texto para começar.",



          textAlign:
              TextAlign.center,



          style:
              TextStyle(

            fontSize:
                18,


            height:
                1.6,


            color:
                _textColor(settings),

          ),

        ),


      ),

    );


  }


}