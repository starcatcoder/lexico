import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

class KeyboardShortcutsService {
  KeyboardShortcutsService._();

  // =========================
  // PLAYER
  // =========================

  static final LogicalKeySet playPause =
      LogicalKeySet(
    LogicalKeyboardKey.space,
  );

  static final LogicalKeySet next =
      LogicalKeySet(
    LogicalKeyboardKey.arrowRight,
  );

  static final LogicalKeySet previous =
      LogicalKeySet(
    LogicalKeyboardKey.arrowLeft,
  );

  // =========================
  // FONT
  // =========================

  static final LogicalKeySet increaseFont =
      LogicalKeySet(
    LogicalKeyboardKey.control,
    LogicalKeyboardKey.equal,
  );

  static final LogicalKeySet decreaseFont =
      LogicalKeySet(
    LogicalKeyboardKey.control,
    LogicalKeyboardKey.minus,
  );

  // =========================
  // MODES
  // =========================

  static final LogicalKeySet focusMode =
      LogicalKeySet(
    LogicalKeyboardKey.keyF,
  );

  static final LogicalKeySet settings =
      LogicalKeySet(
    LogicalKeyboardKey.keyS,
  );

  static final LogicalKeySet darkMode =
      LogicalKeySet(
    LogicalKeyboardKey.keyD,
  );

  static final LogicalKeySet fullscreen =
      LogicalKeySet(
    LogicalKeyboardKey.f11,
  );
}