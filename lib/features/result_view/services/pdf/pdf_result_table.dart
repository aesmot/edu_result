import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/models/class_result_summary.dart';
import 'pdf_layout.dart';
import 'pdf_text_format.dart';

/// Student-wise result table: one row per student, one column per subject.
///
/// Built cell by cell (not with `fromTextArray`) so every cell controls its
/// own alignment, including each line of a two-line heading.
class PdfResultTable {
  PdfResultTable._();

  static pw.Widget build(ClassResultDetail detail) {
    return pw.Table(
      border: pw.TableBorder.all(
        color: PdfColors.grey600,
        width: PdfLayout.borderWidth,
      ),
      // Only the roll column is fixed. Every other column keeps the default
      // intrinsic width, so name and subject columns fit their own content.
      columnWidths: {
        0: const pw.FixedColumnWidth(PdfLayout.rollColumnWidth),
      },
      tableWidth: pw.TableWidth.min,
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      children: [_headerRow(detail), ..._bodyRows(detail)],
    );
  }

  // --- Heading row ---
  static pw.TableRow _headerRow(ClassResultDetail detail) {
    final headings = <String>[
      'Roll',
      'Name',
      for (final subject in detail.subjects)
        PdfTextFormat.twoLines(subject.name),
      'Total',
      'GPA',
      'Grade',
      'Result',
      'Merit',
    ];

    return pw.TableRow(
      // Repeats the heading on every page when the table spans several.
      repeat: true,
      decoration: const pw.BoxDecoration(color: PdfColors.grey300),
      children: [for (final heading in headings) _cell(heading, bold: true)],
    );
  }

  // --- Student rows ---
  static List<pw.TableRow> _bodyRows(ClassResultDetail detail) {
    return [
      for (final row in detail.rows)
        pw.TableRow(
          children: [
            _cell(row.student.roll),
            _cell(
              row.student.name,
              alignment: pw.Alignment.centerLeft,
              textAlign: pw.TextAlign.left,
            ),
            for (final subject in detail.subjects)
              _cell(
                PdfTextFormat.number(
                  row.student.markFor(subject.classSubjectId).total,
                ),
              ),
            _cell(PdfTextFormat.number(row.total)),
            _cell(row.gpa.toStringAsFixed(2)),
            _cell(row.grade),
            _cell(row.passed ? 'Pass' : 'Fail'),
            _cell(row.merit?.toString() ?? '--'),
          ],
        ),
    ];
  }

  /// One table cell. [alignment] moves the text block inside the cell, while
  /// [textAlign] aligns the lines of a multi-line text against each other.
  static pw.Widget _cell(
      String text, {
        bool bold = false,
        pw.Alignment alignment = pw.Alignment.center,
        pw.TextAlign textAlign = pw.TextAlign.center,
      }) {
    return pw.Container(
      alignment: alignment,
      padding: const pw.EdgeInsets.symmetric(
        horizontal: PdfLayout.cellPaddingH,
        vertical: PdfLayout.cellPaddingV,
      ),
      child: pw.Text(
        text,
        textAlign: textAlign,
        style: pw.TextStyle(
          fontSize: PdfLayout.bodyFontSize,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}