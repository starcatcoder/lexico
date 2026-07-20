import 'package:flutter/material.dart';


// ============================================================
// PERFIS DE LEITURA
// ============================================================

enum ReadingProfile {

  standard,

  adhd,

  dyslexia,

  lowVision,

}




// ============================================================
// MODELO DE CONFIGURAÇÕES
// ============================================================

class ReaderSettings {


  final bool darkMode;


  final double fontSize;


  final String fontFamily;


  final double lineHeight;


  final double bionicIntensity;



  // MODO FOCO

  final bool focusMode;



  // RÉGUA DE LEITURA

  final bool rulerEnabled;

  final double rulerHeight;

  final double rulerOpacity;




  // LAYOUT

  final double contentWidth;


  final double letterSpacing;


  final double paragraphSpacing;





  // CORES


  final Color accentColor;


  final Color darkBackground;


  final Color darkCard;





  // PERFIL


  final ReadingProfile profile;





  // MODO NOTURNO


  final bool nightReadingMode;





  // VOZ


  final double speechRate;


  final double speechPitch;


  final double speechVolume;





  // TEMA


  final String themePreset;







  const ReaderSettings({


    required this.darkMode,


    required this.fontSize,


    required this.fontFamily,


    required this.lineHeight,


    required this.bionicIntensity,


    required this.focusMode,



    required this.rulerEnabled,


    required this.rulerHeight,


    required this.rulerOpacity,



    required this.contentWidth,


    required this.letterSpacing,


    required this.paragraphSpacing,



    required this.accentColor,


    required this.darkBackground,


    required this.darkCard,



    required this.profile,



    required this.nightReadingMode,



    required this.speechRate,


    required this.speechPitch,


    required this.speechVolume,



    required this.themePreset,


  });









  // ============================================================
  // PADRÃO
  // ============================================================


  factory ReaderSettings.defaultSettings(){


    return const ReaderSettings(



      darkMode:false,


      fontSize:18,


      fontFamily:"Lexend",


      lineHeight:1.6,


      bionicIntensity:0.45,



      focusMode:false,



      rulerEnabled:false,


      rulerHeight:80,


      rulerOpacity:0.25,



      contentWidth:850,


      letterSpacing:0.2,


      paragraphSpacing:18,



      accentColor:
          Color(0xFF6D5DFB),



      darkBackground:
          Color(0xFF0F172A),



      darkCard:
          Color(0xFF1E293B),




      profile:
          ReadingProfile.standard,



      nightReadingMode:false,



      speechRate:0.5,


      speechPitch:1.0,


      speechVolume:1.0,



      themePreset:
          "midnightBlue",


    );


  }










  // ============================================================
  // ALTERAR CONFIGURAÇÃO
  // ============================================================


  ReaderSettings copyWith({



    bool? darkMode,


    double? fontSize,


    String? fontFamily,


    double? lineHeight,


    double? bionicIntensity,



    bool? focusMode,



    bool? rulerEnabled,


    double? rulerHeight,


    double? rulerOpacity,



    double? contentWidth,



    double? letterSpacing,


    double? paragraphSpacing,



    Color? accentColor,


    Color? darkBackground,


    Color? darkCard,



    ReadingProfile? profile,



    bool? nightReadingMode,



    double? speechRate,


    double? speechPitch,


    double? speechVolume,



    String? themePreset,



  }) {



    return ReaderSettings(



      darkMode:
          darkMode ??
          this.darkMode,



      fontSize:
          fontSize ??
          this.fontSize,



      fontFamily:
          fontFamily ??
          this.fontFamily,



      lineHeight:
          lineHeight ??
          this.lineHeight,



      bionicIntensity:
          bionicIntensity ??
          this.bionicIntensity,



      focusMode:
          focusMode ??
          this.focusMode,



      rulerEnabled:
          rulerEnabled ??
          this.rulerEnabled,



      rulerHeight:
          rulerHeight ??
          this.rulerHeight,



      rulerOpacity:
          rulerOpacity ??
          this.rulerOpacity,



      contentWidth:
          contentWidth ??
          this.contentWidth,



      letterSpacing:
          letterSpacing ??
          this.letterSpacing,



      paragraphSpacing:
          paragraphSpacing ??
          this.paragraphSpacing,



      accentColor:
          accentColor ??
          this.accentColor,



      darkBackground:
          darkBackground ??
          this.darkBackground,



      darkCard:
          darkCard ??
          this.darkCard,



      profile:
          profile ??
          this.profile,



      nightReadingMode:
          nightReadingMode ??
          this.nightReadingMode,



      speechRate:
          speechRate ??
          this.speechRate,



      speechPitch:
          speechPitch ??
          this.speechPitch,



      speechVolume:
          speechVolume ??
          this.speechVolume,



      themePreset:
          themePreset ??
          this.themePreset,


    );


  }










  // ============================================================
  // SALVAR
  // ============================================================


  Map<String,dynamic> toMap(){


    return {


      "darkMode":
          darkMode,


      "fontSize":
          fontSize,


      "fontFamily":
          fontFamily,


      "lineHeight":
          lineHeight,


      "bionicIntensity":
          bionicIntensity,



      "focusMode":
          focusMode,



      "rulerEnabled":
          rulerEnabled,


      "rulerHeight":
          rulerHeight,


      "rulerOpacity":
          rulerOpacity,



      "contentWidth":
          contentWidth,


      "letterSpacing":
          letterSpacing,


      "paragraphSpacing":
          paragraphSpacing,



      "accentColor":
          accentColor.toARGB32(),


      "darkBackground":
          darkBackground.toARGB32(),


      "darkCard":
          darkCard.toARGB32(),



      "profile":
          profile.index,



      "nightReadingMode":
          nightReadingMode,



      "speechRate":
          speechRate,


      "speechPitch":
          speechPitch,


      "speechVolume":
          speechVolume,



      "themePreset":
          themePreset,


    };


  }










  // ============================================================
  // CARREGAR
  // ============================================================


  factory ReaderSettings.fromMap(
      Map<String,dynamic> map){



    final profileIndex =
        (map["profile"] ?? 0)
        .clamp(
          0,
          ReadingProfile.values.length - 1,
        );



    return ReaderSettings(



      darkMode:
          map["darkMode"] ?? false,



      fontSize:
          (map["fontSize"] ?? 18)
          .toDouble(),



      fontFamily:
          map["fontFamily"] ??
          "Lexend",



      lineHeight:
          (map["lineHeight"] ?? 1.6)
          .toDouble(),



      bionicIntensity:
          (map["bionicIntensity"] ?? 0.45)
          .toDouble(),




      focusMode:
          map["focusMode"] ?? false,



      rulerEnabled:
          map["rulerEnabled"] ?? false,



      rulerHeight:
          (map["rulerHeight"] ?? 80)
          .toDouble(),



      rulerOpacity:
          (map["rulerOpacity"] ?? 0.25)
          .toDouble(),



      contentWidth:
          (map["contentWidth"] ?? 850)
          .toDouble(),



      letterSpacing:
          (map["letterSpacing"] ?? 0.2)
          .toDouble(),



      paragraphSpacing:
          (map["paragraphSpacing"] ?? 18)
          .toDouble(),



      accentColor:
          Color(
            map["accentColor"] ??
            const Color(0xFF6D5DFB)
            .toARGB32(),
          ),



      darkBackground:
          Color(
            map["darkBackground"] ??
            const Color(0xFF0F172A)
            .toARGB32(),
          ),



      darkCard:
          Color(
            map["darkCard"] ??
            const Color(0xFF1E293B)
            .toARGB32(),
          ),




      profile:
          ReadingProfile.values[profileIndex],



      nightReadingMode:
          map["nightReadingMode"] ?? false,



      speechRate:
          (map["speechRate"] ?? 0.5)
          .toDouble(),



      speechPitch:
          (map["speechPitch"] ?? 1.0)
          .toDouble(),



      speechVolume:
          (map["speechVolume"] ?? 1.0)
          .toDouble(),



      themePreset:
          map["themePreset"] ??
          "midnightBlue",


    );


  }



}