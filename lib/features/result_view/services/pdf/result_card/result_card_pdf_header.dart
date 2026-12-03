
import 'package:bangla_pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:result_management_system/features/institution/domain/models/institution_info.dart';

import 'result_card_pdf_layout.dart';

/// Top block of the result card PDF: institution, card title and exam.
///
/// Mirrors the on-screen `ResultCardHeader`. It has its own copy of the
/// layout because the class sheet header prints a fixed "Result Sheet" title.
/// Depends only on its inputs, so it never reads providers.
abstract final class ResultCardPdfHeader {
  /// The institution is required here: the caller resolves (or asks for) the
  /// saved details before printing, so the PDF never shows a placeholder.
  static pw.Widget build({
    required InstitutionInfo institution,
    required String examLabel,
  }) {
    final address = institution.address.trim();

    // Why the full-width SizedBox: a PDF Column only grows to its widest
    // child, so without it the block sticks to the left edge instead of
    // centering inside the space the header is given.
    return pw.SizedBox(
      width: double.infinity,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          // --- Institution ---
          pw.Text(
            institution.name,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: ResultCardPdfLayout.institutionFontSize,
            ),
          ),
          if (address.isNotEmpty) ...[
            pw.SizedBox(height: ResultCardPdfLayout.headerLineGap),
            pw.Text(
              address,
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(
                fontSize: ResultCardPdfLayout.addressFontSize,
              ),
            ),
          ],
          pw.SizedBox(height: ResultCardPdfLayout.headerLineGap * 2),

          // --- Card title ---
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(
              horizontal: ResultCardPdfLayout.badgePaddingH,
              vertical: ResultCardPdfLayout.badgePaddingV,
            ),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey700),
              borderRadius: const pw.BorderRadius.all(
                pw.Radius.circular(ResultCardPdfLayout.badgeRadius),
              ),
            ),
            child: pw.Text(
              'Academic Transcript',
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: ResultCardPdfLayout.badgeFontSize,
              ),
            ),
          ),

          // --- Exam (empty until the examination list has loaded) ---
          if (examLabel.isNotEmpty) ...[
            pw.SizedBox(height: ResultCardPdfLayout.headerLineGap * 2),
            pw.Text(
              examLabel,
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(
                fontSize: ResultCardPdfLayout.examFontSize,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
