import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:pdf/widgets.dart' as pw;

class ExportService {
  static Future<void> exportPdf(
    String text,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build:
            (context) => [
              pw.Text(text),
            ],
      ),
    );

    final result =
        await FilePicker.platform.saveFile(
          dialogTitle: 'Salvar PDF',
          fileName: 'focusready.pdf',
        );

    if (result == null) return;

    final file = File(result);

    await file.writeAsBytes(
      await pdf.save(),
    );
  }
}