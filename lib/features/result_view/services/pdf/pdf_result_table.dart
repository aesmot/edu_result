import 'package:bangla_pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

import '../../domain/models/class_result_summary.dart';
import 'pdf_layout.dart';
import 'pdf_text_format.dart';

/// Student-wise result table: one row per student, one column per subject.
class PdfResultTable {
  PdfResultTable._();

  static pw.Widget build(ClassResultDetail detail) {
    return pw.Table(
      border: pw.TableBorder.all(
        color: PdfColors.grey600,
        width: PdfLayout.borderWidth,
      ),
      columnWidths: _columnWidths(detail),
      tableWidth: pw.TableWidth.min,
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      children: [
        _headerRow(detail),
        ..._bodyRows(detail),
      ],
    );
  }

  static pw.TableRow _headerRow(ClassResultDetail detail) {
    final headings = <String>[
      'Roll',
      'Name',
      for (final subject in detail.subjects)
        PdfTextFormat.threeLines(subject.name),
      'Total',
      'GPA',
      'Grade',
      'Merit',
    ];

    return pw.TableRow(
      repeat: true,
      decoration: const pw.BoxDecoration(
        color: PdfColors.grey300,
      ),
      children: [
        for (final heading in headings) _cell(heading, bold: true),
      ],
    );
  }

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
            _cell(row.merit?.toString() ?? '--'),
          ],
        ),
    ];
  }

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

  /// Column order: roll, name, one per subject, total, GPA, grade, merit.
  ///
  /// Why subject width is computed: a fixed narrow column forces long Bangla
  /// words (e.g. "বাংলাদেশ") to break mid-word. Sharing the free page width
  /// among the subjects keeps words whole whenever the class has few subjects.
  static Map<int, pw.TableColumnWidth> _columnWidths(
      ClassResultDetail detail,
      ) {
    const fixedWidth = PdfLayout.rollColumnWidth +
        PdfLayout.nameColumnWidth +
        PdfLayout.totalColumnWidth +
        PdfLayout.gpaColumnWidth +
        PdfLayout.gradeColumnWidth +
        PdfLayout.meritColumnWidth;

    final subjectCount = detail.subjects.length;
    final shared = subjectCount == 0
        ? PdfLayout.subjectColumnMaxWidth
        : (PdfLayout.contentWidth - fixedWidth) / subjectCount;
    final subjectWidth = shared
        .clamp(
      PdfLayout.subjectColumnMinWidth,
      PdfLayout.subjectColumnMaxWidth,
    )
        .toDouble();

    final widths = <int, pw.TableColumnWidth>{
      0: const pw.FixedColumnWidth(PdfLayout.rollColumnWidth),
      1: const pw.FixedColumnWidth(PdfLayout.nameColumnWidth),
    };

    for (var i = 0; i < subjectCount; i++) {
      widths[i + 2] = pw.FixedColumnWidth(subjectWidth);
    }

    final summaryStart = subjectCount + 2;
    widths[summaryStart] =
    const pw.FixedColumnWidth(PdfLayout.totalColumnWidth);
    widths[summaryStart + 1] =
    const pw.FixedColumnWidth(PdfLayout.gpaColumnWidth);
    widths[summaryStart + 2] =
    const pw.FixedColumnWidth(PdfLayout.gradeColumnWidth);
    widths[summaryStart + 3] =
    const pw.FixedColumnWidth(PdfLayout.meritColumnWidth);

    return widths;
  }
}