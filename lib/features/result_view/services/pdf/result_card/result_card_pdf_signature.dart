import 'package:bangla_pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:result_management_system/features/result_view/services/pdf/pdf_layout.dart';

import 'result_card_pdf_layout.dart';

/// Three signature slots at the bottom of the result card PDF.
///
/// Mirrors the on-screen `ResultCardSignature`: only the principal's name is
/// known (from the institution settings); the class teacher and the head of
/// the exam department sign by hand, so their slots show just the line and
/// the title.
abstract final class ResultCardPdfSignature {
  /// [principalName] is printed above the "Principal" title when not empty.
  static pw.Widget build({String? principalName}) {
    final principal = principalName?.trim();

    return pw.Padding(
      // Why: the gap above the lines is the room left for the actual
      // signatures.
      padding: const pw.EdgeInsets.only(
        top: ResultCardPdfLayout.signatureTopGap,
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(child: _slot('শ্রেণী শিক্ষক')),
          pw.SizedBox(width: ResultCardPdfLayout.signatureSlotGap),
          pw.Expanded(child: _slot('পরিক্ষা কমিটি প্রধান.')),
          pw.SizedBox(width: ResultCardPdfLayout.signatureSlotGap),
          pw.Expanded(
            child: _slot(
              'অধ্যক্ষ',
              name: (principal == null || principal.isEmpty)
                  ? null
                  : principal,
            ),
          ),
        ],
      ),
    );
  }

  /// One signature block: line, an optional printed name and the title.
  static pw.Widget _slot(String title, {String? name}) {
    return pw.Column(
      children: [
        pw.Container(
          width: double.infinity,
          height: PdfLayout.borderWidth * 2,
          color: PdfColors.black,
        ),
        pw.SizedBox(height: PdfLayout.cellPaddingV),
        if (name != null)
          pw.Text(
            name,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: ResultCardPdfLayout.bodyFontSize,
            ),
          ),
        pw.Text(
          title,
          textAlign: pw.TextAlign.center,
          style: const pw.TextStyle(
            fontSize: ResultCardPdfLayout.bodyFontSize,
          ),
        ),
      ],
    );
  }
}
