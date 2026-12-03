import 'package:bangla_pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:result_management_system/features/result_view/domain/models/result_card_data.dart';
import 'package:result_management_system/features/result_view/services/pdf/pdf_layout.dart';
import 'package:result_management_system/features/result_view/services/pdf/pdf_text_format.dart';

import 'result_card_pdf_layout.dart';

/// Subject-wise marks table of one student's result card PDF.
///
/// Mirrors the on-screen `ResultCardMarksTable`: component columns (MCQ /
/// Written / Practical) appear only when the class has a maximum for them,
/// and a failed subject turns its whole row red. Built cell by cell, like the
/// class sheet table, so every cell controls its own alignment.
abstract final class ResultCardPdfMarksTable {
  static const PdfColor _failColor = PdfColors.red800;

  static pw.Widget build(ResultCardData data) {
    return pw.Table(
      border: pw.TableBorder.all(
        color: PdfColors.grey600,
        width: PdfLayout.borderWidth,
      ),
      columnWidths: _columnWidths(data),
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      children: [
        _headerRow(data),
        for (final line in data.lines) _lineRow(line, data),
      ],
    );
  }

  // --- Column widths ---

  /// Only the subject column is flexible, so a long subject name wraps
  /// instead of pushing the number columns off the page.
  static Map<int, pw.TableColumnWidth> _columnWidths(ResultCardData data) {
    return <pw.TableColumnWidth>[
      const pw.FlexColumnWidth(),
      const pw.FixedColumnWidth(ResultCardPdfLayout.fullWidth),
      if (data.showMcq)
        const pw.FixedColumnWidth(ResultCardPdfLayout.componentWidth),
      if (data.showWritten)
        const pw.FixedColumnWidth(ResultCardPdfLayout.componentWidth),
      if (data.showPractical)
        const pw.FixedColumnWidth(ResultCardPdfLayout.componentWidth),
      const pw.FixedColumnWidth(ResultCardPdfLayout.totalWidth),
      const pw.FixedColumnWidth(ResultCardPdfLayout.highestWidth),
      const pw.FixedColumnWidth(ResultCardPdfLayout.gradeWidth),
      const pw.FixedColumnWidth(ResultCardPdfLayout.pointWidth),
    ].asMap();
  }

  // --- Heading row ---
  static pw.TableRow _headerRow(ResultCardData data) {
    final headings = <String>[
      'Subject',
      'Full',
      if (data.showMcq) 'MCQ',
      if (data.showWritten) 'Written',
      if (data.showPractical) 'Practical',
      'Total',
      'Highest',
      'Grade',
      'Point',
    ];

    return pw.TableRow(
      // Repeats the heading if a very long class spills onto a second page.
      repeat: true,
      decoration: const pw.BoxDecoration(color: PdfColors.grey300),
      children: [
        for (var i = 0; i < headings.length; i++)
          _cell(headings[i], bold: true, start: i == 0),
      ],
    );
  }

  // --- Subject row ---
  static pw.TableRow _lineRow(ResultCardSubjectLine line, ResultCardData data) {
    final subject = line.subject;
    final mark = line.mark;
    final result = line.result;
    final color = (result != null && !result.passed) ? _failColor : null;

    return pw.TableRow(
      children: [
        _cell(subject.name, bold: true, start: true, color: color),
        _cell(PdfTextFormat.number(subject.fullMarks), color: color),
        if (data.showMcq)
          _cell(_component(subject.mcqMax, mark.mcq), color: color),
        if (data.showWritten)
          _cell(_component(subject.writtenMax, mark.written), color: color),
        if (data.showPractical)
          _cell(_component(subject.practicalMax, mark.practical), color: color),
        _cell(PdfTextFormat.number(line.total), bold: true, color: color),
        _cell(PdfTextFormat.number(line.highest), color: color),
        _cell(result?.grade ?? '--', bold: true, color: color),
        _cell(
          result == null ? '--' : result.point.toStringAsFixed(2),
          color: color,
        ),
      ],
    );
  }

  /// A component the subject has no maximum for, or one with no mark entered
  /// yet, shows "--". An entered 0 is a real score and stays "0".
  static String _component(num max, num? value) =>
      max <= 0 || value == null ? '--' : PdfTextFormat.number(value);

  /// One table cell. [start] left-aligns the text (the subject name); every
  /// other cell is centred.
  static pw.Widget _cell(
      String text, {
        bool bold = false,
        bool start = false,
        PdfColor? color,
      }) {
    return pw.Container(
      alignment: start ? pw.Alignment.centerLeft : pw.Alignment.center,
      padding: const pw.EdgeInsets.symmetric(
        horizontal: PdfLayout.cellPaddingH,
        vertical: PdfLayout.cellPaddingV,
      ),
      child: pw.Text(
        text,
        textAlign: start ? pw.TextAlign.left : pw.TextAlign.center,
        style: pw.TextStyle(
          fontSize: ResultCardPdfLayout.bodyFontSize,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color,
        ),
      ),
    );
  }
}
