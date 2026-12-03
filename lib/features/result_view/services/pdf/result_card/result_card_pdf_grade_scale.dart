import 'package:bangla_pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:result_management_system/features/action_management/screen/marks_grade_management/grade_calculation/domain/models/grade_scale.dart';
import 'package:result_management_system/features/result_view/services/pdf/pdf_layout.dart';

import 'result_card_pdf_layout.dart';

/// Small "Marks | Grade" key printed beside the card header.
///
/// Mirrors the on-screen `ResultCardGradeScale`, but takes the scale as a
/// plain list so the PDF code never reads a provider.
abstract final class ResultCardPdfGradeScale {
  /// Returns an empty box when [scales] is empty, because the card is still
  /// useful without the key.
  static pw.Widget build(List<GradeScale> scales) {
    if (scales.isEmpty) return pw.SizedBox();

    // Highest band first, like a printed mark sheet. Sorted on a copy so the
    // caller's list is never reordered.
    final sorted = [...scales]
      ..sort((a, b) => b.minMarks.compareTo(a.minMarks));

    return pw.Table(
      border: pw.TableBorder.all(
        color: PdfColors.grey600,
        width: PdfLayout.borderWidth,
      ),
      // Hugs its content, so the key stays narrow beside the header.
      tableWidth: pw.TableWidth.min,
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      children: [
        // --- Heading row ---
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [_cell('Marks', bold: true), _cell('Grade', bold: true)],
        ),

        // --- One row per grade band ---
        for (final scale in sorted)
          pw.TableRow(
            children: [
              _cell('${scale.minMarks} - ${scale.maxMarks}'),
              _cell(scale.grade, bold: true),
            ],
          ),
      ],
    );
  }

  /// One centred cell of the key.
  static pw.Widget _cell(String text, {bool bold = false}) {
    return pw.Container(
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.symmetric(
        horizontal: ResultCardPdfLayout.keyCellPaddingH,
        vertical: ResultCardPdfLayout.keyCellPaddingV,
      ),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          fontSize: ResultCardPdfLayout.keyFontSize,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}
