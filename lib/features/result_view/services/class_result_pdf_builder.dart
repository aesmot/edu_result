import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../institution/domain/models/institution_info.dart';
import '../domain/models/class_result_summary.dart';
import 'pdf/pdf_header_section.dart';
import 'pdf/pdf_layout.dart';
import 'pdf/pdf_result_table.dart';
import 'pdf/pdf_signature_section.dart';

/// Builds the printable class result sheet (landscape A4).
///
/// Only assembles the page; each block lives in its own file under `pdf/`.
/// It depends only on its inputs, so it never reads providers or UI state.
class ClassResultPdfBuilder {
  ClassResultPdfBuilder._();

  /// Returns the PDF bytes for one class and examination.
  static Future<Uint8List> build({
    required InstitutionInfo institution,
    required String examLabel,
    required String className,
    required ClassResultDetail detail,
  }) async {
    // Bengali glyphs need a Bengali font; the default PDF font cannot draw them.
    final regular = await PdfGoogleFonts.notoSansBengaliRegular();
    final bold = await PdfGoogleFonts.notoSansBengaliBold();

    final document = pw.Document(
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
    );

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(PdfLayout.pageMargin),
        // Centers the content-sized table; wrapping it in a Center widget
        // would stop it from splitting across pages.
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