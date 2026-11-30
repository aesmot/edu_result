import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../institution/domain/models/institution_info.dart';
import 'pdf_layout.dart';

/// Bottom block of the result sheet: class teacher and principal signatures.
class PdfSignatureSection {
  PdfSignatureSection._();

  static pw.Widget build(InstitutionInfo institution) {
    // Centered pair with a fixed gap, so the blocks never drift to the page
    // edges however wide the table is.
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.center,
      children: [
        _slot('শ্রেণি শিক্ষকের স্বাক্ষর'),
        pw.SizedBox(width: PdfLayout.signatureGap),
        _slot('অধ্যক্ষ / সুপারের স্বাক্ষর', name: institution.principalName),
      ],
    );
  }

  /// One signature block: line, label and an optional printed name.
  static pw.Widget _slot(String label, {String? name}) {
    return pw.Column(
      children: [
        pw.Container(
          width: PdfLayout.signatureLineWidth,
          height: PdfLayout.borderWidth * 2,
          color: PdfColors.black,
        ),
        pw.SizedBox(height: PdfLayout.cellPaddingV),
        pw.Text(
          label,
          style: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            fontSize: PdfLayout.bodyFontSize + 1,
          ),
        ),
        // The principal's name sits lower, clearly apart from the label.
        if (name != null && name.isNotEmpty) ...[
          pw.SizedBox(height: PdfLayout.principalNameGap),
          pw.Text(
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