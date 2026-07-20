import 'dart:io';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart'; // Import necessário para o debugPrint

class FileService {
  /// Abre o seletor de arquivos e retorna o conteúdo do texto.

  static Future<String?> pickAndReadText() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt', 'md'],
        withData: true, // Necessário para a Web carregar o arquivo na memória
      );

      if (result != null && (result.files.single.path != null || result.files.single.bytes != null)) {
        
        // --- CASO WEB ---
        if (kIsWeb) {
          if (result.files.single.bytes != null) {
            return utf8.decode(result.files.single.bytes!);
          }
        } 
        // --- CASO MOBILE (Android/iOS) ---
        else {
          final file = File(result.files.single.path!);
          return await file.readAsString();
        }
      }
    } catch (e) {
      debugPrint('Erro ao ler arquivo: $e');
    }
    return null;
  }
}