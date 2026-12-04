import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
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

  /// Bundled Bengali fonts (declared under `assets/fonts/` in pubspec.yaml).
  static const String _regularAsset =
      'assets/fonts/NotoSansBengali-Regular.ttf';
  static const String _boldAsset = 'assets/fonts/NotoSansBengali-Bold.ttf';

  /// Returns the PDF bytes for one class and examination.
  static Future<Uint8List> build({
    required InstitutionInfo institution,
    required String examLabel,
    required String className,
    required ClassResultDetail detail,
  }) async {
    // Why: without a theme font the PDF falls back to Helvetica, which has no
    // Bengali glyphs. Bangla conjuncts are not joined at this stage.
    final document = pw.Document(theme: await _loadTheme());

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

  /// Reads the bundled fonts and wraps them as the document theme.
  static Future<pw.ThemeData> _loadTheme() async {
    final regular = pw.Font.ttf(await rootBundle.load(_regularAsset));
    final bold = pw.Font.ttf(await rootBundle.load(_boldAsset));
    return pw.ThemeData.withFont(base: regular, bold: bold);
  }
}