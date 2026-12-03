import 'package:bangla_pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:result_management_system/features/result_view/domain/models/result_card_data.dart';
import 'package:result_management_system/features/result_view/services/pdf/pdf_layout.dart';
import 'package:result_management_system/features/result_view/services/pdf/pdf_text_format.dart';

import 'result_card_pdf_layout.dart';

/// The two bordered "Label : value" strips of the result card PDF: student
/// info and the overall summary.
///
/// Both share one strip frame and one item style, so they cannot drift apart.
/// Shows numbers the main result sheet already calculated; nothing is
/// recalculated here.
abstract final class ResultCardPdfStrips {
  static const PdfColor _passColor = PdfColors.green800;
  static const PdfColor _failColor = PdfColors.red800;

  // --- Student info ---

  /// Name, class and roll in one strip.
  static pw.Widget studentInfo({
    required String name,
    required String className,
    required String roll,
  }) {
    return _strip(
      child: _items([
        _item('Name', name),
        _item('Class', className),
        _item('Roll', roll),
      ]),
    );
  }

  // --- Summary ---

  /// Total, GPA, grade, pass/fail and merit position of the student.
  static pw.Widget summary(ResultCardData data) {
    final row = data.row;
    final merit = row.merit;

    return _strip(
      fill: PdfColors.grey100,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _items([
            _item('Total Marks', PdfTextFormat.number(row.total)),
            _item('GPA', row.gpa.toStringAsFixed(2)),
            _item(
              'Grade',
              row.grade,
              color: row.passed ? null : _failColor,
            ),
            _resultBadge(passed: row.passed),
          ]),
          pw.SizedBox(height: ResultCardPdfLayout.headerLineGap * 2),

          // Failed students have no merit position.
          _item(
            'Merit Position',
            merit == null ? '--' : '$merit out of ${data.totalStudents}',
          ),
        ],
      ),
    );
  }

  // --- Shared building blocks ---

  /// Bordered, rounded frame around a strip's content.
  static pw.Widget _strip({required pw.Widget child, PdfColor? fill}) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(
        horizontal: ResultCardPdfLayout.stripPaddingH,
        vertical: ResultCardPdfLayout.stripPaddingV,
      ),
      decoration: pw.BoxDecoration(
        color: fill,
        border: pw.Border.all(
          color: PdfColors.grey600,
          width: PdfLayout.borderWidth,
        ),
        borderRadius: const pw.BorderRadius.all(
          pw.Radius.circular(ResultCardPdfLayout.stripRadius),
        ),
      ),
      child: child,
    );
  }

  /// Spreads [items] across the strip; the last ones drop to a new line
  /// instead of overflowing when the strip is too narrow.
  static pw.Widget _items(List<pw.Widget> items) {
    return pw.Wrap(
      alignment: pw.WrapAlignment.spaceBetween,
      crossAxisAlignment: pw.WrapCrossAlignment.center,
      spacing: ResultCardPdfLayout.stripItemGap,
      runSpacing: ResultCardPdfLayout.headerLineGap,
      children: items,
    );
  }

  /// One "Label : value" pair; the value is bold so it stands out.
  static pw.Widget _item(String label, String value, {PdfColor? color}) {
    return pw.RichText(
      text: pw.TextSpan(
        style: const pw.TextStyle(fontSize: ResultCardPdfLayout.bodyFontSize),
        children: [
          pw.TextSpan(text: '$label : '),
          pw.TextSpan(
            text: value,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  /// Green "Pass" or red "Fail" box, worded like the main result table.
  static pw.Widget _resultBadge({required bool passed}) {
    final color = passed ? _passColor : _failColor;

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(
        horizontal: ResultCardPdfLayout.badgePaddingH,
        vertical: ResultCardPdfLayout.badgePaddingV,
      ),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: color),
        borderRadius: const pw.BorderRadius.all(
          pw.Radius.circular(ResultCardPdfLayout.badgeRadius),
        ),
      ),
      child: pw.Text(
        passed ? 'Pass' : 'Fail',
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: ResultCardPdfLayout.bodyFontSize,
          color: color,
        ),
      ),
    );
  }
}
