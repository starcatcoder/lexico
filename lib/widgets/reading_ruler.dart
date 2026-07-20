import 'dart:ui';

import 'package:flutter/material.dart';

class ReadingRuler
    extends StatefulWidget {

  final double initialTop;

  const ReadingRuler({
    super.key,
    this.initialTop = 220,
  });

  @override
  State<ReadingRuler> createState() =>
      _ReadingRulerState();
}

class _ReadingRulerState
    extends State<ReadingRuler> {

  late double top;

  @override
  void initState() {
    super.initState();

    top = widget.initialTop;
  }

  @override
  Widget build(BuildContext context) {

    return Positioned(
      top: top,
      left: 0,
      right: 0,

      child: MouseRegion(
        cursor:
            SystemMouseCursors.resizeUpDown,

        child: GestureDetector(
          behavior:
              HitTestBehavior.translucent,

          onVerticalDragUpdate: (
            details,
          ) {
            setState(() {
              top += details.delta.dy;
            });
          },

          child: AnimatedContainer(
            duration:
                const Duration(
                  milliseconds: 120,
                ),

            height: 70,

            margin:
                const EdgeInsets.symmetric(
                  horizontal: 24,
                ),

            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(20),

              gradient: LinearGradient(
                begin:
                    Alignment.topCenter,

                end:
                    Alignment.bottomCenter,

                colors: [
                  Colors.transparent,

                  Colors.yellow.withValues(alpha: 
                    0.10,
                  ),

                  Colors.yellow.withValues(alpha: 
                    0.22,
                  ),

                  Colors.yellow.withValues(alpha: 
                    0.10,
                  ),

                  Colors.transparent,
                ],
              ),

              border: Border.all(
                color:
                    Colors.yellow.withValues(alpha: 
                  0.25,
                ),
              ),

              boxShadow: [
                BoxShadow(
                  color:
                      Colors.yellow.withValues(alpha: 
                    0.10,
                  ),

                  blurRadius: 16,
                ),
              ],
            ),

            child: ClipRRect(
              borderRadius:
                  BorderRadius.circular(20),

              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 2,
                  sigmaY: 2,
                ),

                child: Container(
                  color: Colors.transparent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}



