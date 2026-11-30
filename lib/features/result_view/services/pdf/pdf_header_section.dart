import 'package:pdf/widgets.dart' as pw;

import '../../../institution/domain/models/institution_info.dart';
import 'pdf_layout.dart';

/// Top block of the result sheet: institution name, address and title line.
class PdfHeaderSection {
  PdfHeaderSection._();

  static pw.Widget build({
    required InstitutionInfo institution,
    required String examLabel,
    required String className,
  }) {
    // Why the full-width SizedBox: a PDF Column only grows to its widest
    // child, so without it the whole block sticks to the left edge instead
    // of centering above the table.
    return pw.SizedBox(
      width: double.infinity,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(
            institution.name,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: PdfLayout.titleFontSize,
            ),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: PdfLayout.cellPaddingV),
          pw.Text(
            institution.address,
            style: const pw.TextStyle(fontSize: PdfLayout.addressFontSize),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: PdfLayout.sectionGap / 2),
          pw.Text(
            'Result Sheet  |  $examLabel  |  $className',
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: PdfLayout.subtitleFontSize,
            ),
            textAlign: pw.TextAlign.center,
          ),
        ],
      ),
    );
  }
}