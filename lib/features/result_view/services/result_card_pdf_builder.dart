import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:result_management_system/features/action_management/screen/marks_grade_management/grade_calculation/domain/models/grade_scale.dart';
import 'package:result_management_system/features/institution/domain/models/institution_info.dart';
import 'package:result_management_system/features/result_view/domain/models/result_card_data.dart';

import 'pdf/pdf_layout.dart';
import 'pdf/result_card/result_card_pdf_grade_scale.dart';
import 'pdf/result_card/result_card_pdf_header.dart';
import 'pdf/result_card/result_card_pdf_layout.dart';
import 'pdf/result_card/result_card_pdf_marks_table.dart';
import 'pdf/result_card/result_card_pdf_signature.dart';
import 'pdf/result_card/result_card_pdf_strips.dart';

/// Builds the printable result card of one student (A4 portrait).
///
/// Only assembles the page; each block lives in its own file under
/// `pdf/result_card/`. It depends only on its inputs, so it never reads
/// providers or UI state.
class ResultCardPdfBuilder {
  ResultCardPdfBuilder._();

  /// Bengali font theme, loaded once per app session.
  ///
  /// Why cached: the fonts come from the network, and printing several cards
  /// in a row (prev / next) would otherwise download them every time.
  static Future<pw.ThemeData>? _theme;

  /// Returns the PDF bytes for [data].
  ///
  /// [gradeScales] fills the "Marks | Grade" key beside the header; an empty
  /// list simply leaves the key out.
  static Future<Uint8List> build({
    required InstitutionInfo institution,
    required ResultCardData data,
    required List<GradeScale> gradeScales,
  }) async {
    final document = pw.Document(theme: await _loadTheme());
    final student = data.row.student;

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(PdfLayout.pageMargin),
        build: (_) => [
          // --- Header and grade key ---
          _headerWithKey(
            institution: institution,
            examLabel: data.examLabel,
            gradeScales: gradeScales,
          ),
          pw.SizedBox(height: ResultCardPdfLayout.blockGap),

          // --- Student ---
          ResultCardPdfStrips.studentInfo(
            name: student.name,
            className: data.className,
            roll: student.roll,
          ),
          pw.SizedBox(height: ResultCardPdfLayout.blockGap),

          // --- Marks ---
          ResultCardPdfMarksTable.build(data),
          pw.SizedBox(height: ResultCardPdfLayout.blockGap),

          // --- Summary and signatures ---
          ResultCardPdfStrips.summary(data),
          ResultCardPdfSignature.build(
            principalName: institution.principalName,
          ),
        ],
      ),
    );

    return document.save();
  }

  /// Header with the grade key at its right, like the on-screen card.
  ///
  /// Without a grade scale the header stands alone, so it stays centred
  /// instead of leaving an empty gap on the right.
  static pw.Widget _headerWithKey({
    required InstitutionInfo institution,
    required String examLabel,
    required List<GradeScale> gradeScales,
  }) {
    final header = ResultCardPdfHeader.build(
      institution: institution,
      examLabel: examLabel,
    );
    if (gradeScales.isEmpty) return header;

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(child: header),
        pw.SizedBox(width: ResultCardPdfLayout.keyGap),
        ResultCardPdfGradeScale.build(gradeScales),
      ],
    );
  }

  // --- Font theme ---

  /// Returns the cached theme, fetching the fonts on first use.
  static Future<pw.ThemeData> _loadTheme() => _theme ??= _fetchTheme();

  /// Bengali glyphs need a Bengali font; the default PDF font cannot draw
  /// them.
  static Future<pw.ThemeData> _fetchTheme() async {
    try {
      final regular = await PdfGoogleFonts.notoSansBengaliRegular();
      final bold = await PdfGoogleFonts.notoSansBengaliBold();
      return pw.ThemeData.withFont(base: regular, bold: bold);
    } catch (_) {
      // Why reset: a failed download (for example offline) must not be
      // cached, so the next print tries the network again.
      _theme = null;
      rethrow;
    }
  }
}