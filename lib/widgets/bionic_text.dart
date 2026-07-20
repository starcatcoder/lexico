import 'package:flutter/material.dart';

class BionicText extends StatelessWidget {
  final String text;

  final int activeWordIndex;

  final double fontSize;

  final double lineHeight;

  final double letterSpacing;

  final double intensity;

  final String fontFamily;

  final Color? activeWordColor;

  final GlobalKey activeWordKey;


  const BionicText({

    super.key,

    required this.text,

    required this.activeWordIndex,

    required this.fontSize,

    required this.lineHeight,

    required this.letterSpacing,

    required this.intensity,

    required this.fontFamily,

    required this.activeWordKey,

    this.activeWordColor,

  });



  @override
  Widget build(BuildContext context) {


    final theme =
        Theme.of(context);



    final textColor =
        theme.brightness == Brightness.dark

            ? const Color(0xFFE8ECF3)

            : const Color(0xFF111827);



    final tokens =
        _prepareText(text);



    int wordCounter = 0;



    final spans =
        <InlineSpan>[];



    for (final token in tokens) {


      if (token == "\n") {

        spans.add(
          const TextSpan(
            text: "\n\n",
          ),
        );

        continue;

      }



      final index =
          wordCounter;



      final isActive =
          index == activeWordIndex;



      if (isActive) {


        spans.add(

          WidgetSpan(

            alignment:
                PlaceholderAlignment.baseline,


            baseline:
                TextBaseline.alphabetic,


            child:

                Container(

              key:
                  activeWordKey,


              padding:
                  const EdgeInsets.symmetric(

                    horizontal: 5,

                    vertical: 2,

                  ),


              decoration:
                  BoxDecoration(

                color:

                    activeWordColor ??

                    theme
                        .colorScheme
                        .primary
                        .withValues(
                          alpha: 0.25,
                        ),


                borderRadius:
                    BorderRadius.circular(
                      6,
                    ),

              ),


              child:

                  RichText(

                text:

                    _buildWord(

                      token,

                      textColor,

                    ),

              ),

            ),

          ),

        );


      } else {


        spans.add(

          _buildWord(

            token,

            textColor,

          ),

        );


        spans.add(

          TextSpan(

            text:
                " ",

          ),

        );


      }



      wordCounter++;


    }





    return RichText(


      textAlign:
          TextAlign.left,


      text:

          TextSpan(

            children:
                spans,


            style:
                _baseStyle(
                  textColor,
                ),

          ),


    );


  }









  TextSpan _buildWord(
      String word,
      Color color,
  ) {


    if (word.isEmpty) {

      return const TextSpan();

    }



    final split =
        _calculateSplit(
          word,
          intensity,
        );



    return TextSpan(

      children: [



        TextSpan(

          text:
              word.substring(
                0,
                split,
              ),


          style:

              _baseStyle(color)

                  .copyWith(

                    fontWeight:
                        FontWeight.w900,

                  ),

        ),





        TextSpan(

          text:
              word.substring(
                split,
              ),


          style:
              _baseStyle(color),

        ),



      ],

    );

  }











  TextStyle _baseStyle(
      Color color,
  ) {


    return TextStyle(

      color:
          color,


      fontFamily:
          fontFamily,


      fontSize:
          fontSize,


      height:
          lineHeight,


      letterSpacing:
          letterSpacing,


    );


  }









  List<String> _prepareText(
      String value,
  ) {


    final clean =

        value

            .replaceAll(
              RegExp(r'[ \t]+'),
              ' ',
            )

            .replaceAll(
              RegExp(r'\n{3,}'),
              '\n\n',
            )

            .trim();




    final result =
        <String>[];



    final paragraphs =
        clean.split('\n');



    for (final paragraph in paragraphs) {


      if (paragraph.trim().isEmpty) {

        result.add("\n");

        continue;

      }



      final words =
          paragraph
              .trim()
              .split(' ');



      result.addAll(words);



      result.add("\n");


    }



    return result;


  }











  int _calculateSplit(
      String word,
      double value,
  ) {


    if (word.length <= 1) {

      return word.length;

    }



    final split =
        (word.length * value)
            .round();



    return split.clamp(
      1,
      word.length - 1,
    );


  }


}