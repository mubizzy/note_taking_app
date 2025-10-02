import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';

class PdfExportUtil {
  static Future<File> exportNoteToPdf(Note note) async {
    final pdf = pw.Document();

    // Create a PDF document
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Title
              pw.Text(
                note.title,
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              
              // Dates
              pw.Text(
                'Created: ${DateFormat('MMM dd, yyyy - HH:mm').format(note.createdAt)}',
                style: const pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey700,
                ),
              ),
              pw.Text(
                'Last Modified: ${DateFormat('MMM dd, yyyy - HH:mm').format(note.modifiedAt)}',
                style: const pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 5),
              
              // Tags
              if (note.tags.isNotEmpty)
                pw.Row(
                  children: [
                    pw.Text(
                      'Tags: ',
                      style: const pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.grey700,
                      ),
                    ),
                    pw.Text(
                      note.tags.join(', '),
                      style: const pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.blue700,
                      ),
                    ),
                  ],
                ),
              pw.SizedBox(height: 20),
              
              // Content
              pw.Text(
                note.content,
                style: const pw.TextStyle(fontSize: 14),
              ),
            ],
          );
        },
      ),
    );

    // Save the PDF file
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/${note.title.replaceAll(' ', '_')}.pdf');
    await file.writeAsBytes(await pdf.save());
    
    return file;
  }
}