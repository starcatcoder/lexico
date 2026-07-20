import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/reading_session_controller.dart';
import 'bionic_text.dart';


class TransformedTextPanel extends StatelessWidget {

  const TransformedTextPanel({
    super.key,
  });


  @override
  Widget build(BuildContext context) {


    final controller =
        context.watch<ReadingSessionController>();


    return RepaintBoundary(

      child: Card(

        margin:
            const EdgeInsets.all(16),


        child: Padding(

          padding:
              const EdgeInsets.all(20),


          child:
          controller.displayList.isEmpty


          ?

          const Center(

            child: Text(

              "Nenhum texto carregado.\n\n"
              "Importe um PDF ou cole um texto "
              "para iniciar a leitura.",

              textAlign:
                  TextAlign.center,

            ),

          )


          :

          SingleChildScrollView(

            child: BionicText(

              text:
                  controller.displayList.join(' '),


              activeWordIndex:
                  controller.currentIndex,


              fontSize:
                  20,


              lineHeight:
                  1.5,


              letterSpacing:
                  0.5,


              intensity:
                  0.4,


              fontFamily:
                  'Lexend',


              activeWordKey:
                  controller.activeWordKey,

            ),

          ),

        ),

      ),

    );

  }

}