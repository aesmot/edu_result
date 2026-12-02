
import 'package:bangla_pdf/bangla_pdf.dart' as bp;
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
    return pw.SizedBox(
      width: double.infinity,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          bp.Text(
            institution.name,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: PdfLayout.titleFontSize,
            ),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: PdfLayout.cellPaddingV),
          bp.Text(
            institution.address,
            style: const pw.TextStyle(
              fontSize: PdfLayout.addressFontSize,
            ),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: PdfLayout.sectionGap / 2),
          bp.Text(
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
