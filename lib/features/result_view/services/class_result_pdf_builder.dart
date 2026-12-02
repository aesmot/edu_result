
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../institution/domain/models/institution_info.dart';
import '../domain/models/class_result_summary.dart';
import 'pdf/pdf_header_section.dart';
import 'pdf/pdf_layout.dart';
import 'pdf/pdf_result_table.dart';
import 'pdf/pdf_signature_section.dart';

/// Builds the printable class result sheet (landscape A4).
class ClassResultPdfBuilder {
  ClassResultPdfBuilder._();

  /// Returns the PDF bytes for one class and examination.
  static Future<Uint8List> build({
    required InstitutionInfo institution,
    required String examLabel,
    required String className,
    required ClassResultDetail detail,
  }) async {
    // Bangla-aware text widgets use bangla_pdf's built-in Unicode font.
    final document = pw.Document();

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(PdfLayout.pageMargin),
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        build: (_) => [
          PdfHeaderSection.build(
            institution: institution,
            examLabel: examLabel,
            className: className,
          ),
          pw.SizedBox(height: PdfLayout.tableTopGap),
          PdfResultTable.build(detail),
          pw.SizedBox(height: PdfLayout.signatureTopGap),
          PdfSignatureSection.build(institution),
        ],
      ),
    );

    return document.save();
  }
}
