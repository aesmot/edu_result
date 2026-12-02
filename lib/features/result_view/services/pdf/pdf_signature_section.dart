
import 'package:bangla_pdf/bangla_pdf.dart' as bp;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../institution/domain/models/institution_info.dart';
import 'pdf_layout.dart';

/// Bottom block of the result sheet: class teacher and principal signatures.
class PdfSignatureSection {
  PdfSignatureSection._();

  static pw.Widget build(InstitutionInfo institution) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.center,
      children: [
        _slot('শ্রেণি শিক্ষকের স্বাক্ষর'),
        pw.SizedBox(width: PdfLayout.signatureGap),
        _slot(
          'অধ্যক্ষ / সুপারের স্বাক্ষর',
          name: institution.principalName,
        ),
      ],
    );
  }

  static pw.Widget _slot(String label, {String? name}) {
    return pw.Column(
      children: [
        pw.Container(
          width: PdfLayout.signatureLineWidth,
          height: PdfLayout.borderWidth * 2,
          color: PdfColors.black,
        ),
        pw.SizedBox(height: PdfLayout.cellPaddingV),
        bp.Text(
          label,
          style: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            fontSize: PdfLayout.bodyFontSize + 1,
          ),
        ),
        if (name != null && name.isNotEmpty) ...[
          pw.SizedBox(height: PdfLayout.principalNameGap),
          bp.Text(
            name,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: PdfLayout.bodyFontSize + 2,
            ),
          ),
        ],
      ],
    );
  }
}
