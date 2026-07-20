import 'package:flutter/material.dart';


class FocusOverlay extends StatelessWidget {

  final Widget child;

  final bool enabled;

  final Color overlayColor;

  final double overlayOpacity;

  final double focusHeight;



  const FocusOverlay({

    super.key,

    required this.child,

    required this.enabled,

    required this.overlayColor,

    required this.overlayOpacity,

    this.focusHeight = 80,

  });



  @override
  Widget build(BuildContext context) {


    if (!enabled) {

      return child;

    }



    return RepaintBoundary(

      child: Stack(

        fit: StackFit.expand,


        children: [


          child,



          IgnorePointer(

            child: Column(

              children: [



                Expanded(

                  child:
                      _buildMaskPart(),

                ),




                AnimatedContainer(

                  duration:
                      const Duration(
                        milliseconds: 200,
                      ),


                  height:
                      focusHeight,



                  decoration:
                      BoxDecoration(

                    color:
                        overlayColor.withValues(
                          alpha:0.06,
                        ),



                    border:
                        Border.symmetric(

                      horizontal:
                          BorderSide(

                        color:
                            overlayColor.withValues(
                              alpha:0.45,
                            ),

                        width:
                            2,

                      ),

                    ),



                    boxShadow: [

                      BoxShadow(

                        color:
                            overlayColor.withValues(
                              alpha:0.12,
                            ),

                        blurRadius:
                            12,

                        spreadRadius:
                            2,

                      ),

                    ],


                  ),



                ),





                Expanded(

                  child:
                      _buildMaskPart(),

                ),



              ],

            ),

          ),



        ],

      ),

    );

  }






  Widget _buildMaskPart(){


    return Container(

      color:
          overlayColor.withValues(

            alpha:
                overlayOpacity
                    .clamp(
                      0.0,
                      1.0,
                    ),

          ),

    );

  }


}