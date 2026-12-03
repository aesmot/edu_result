import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';

import '../../../domain/models/result_card_data.dart';
import '../result_table_cell.dart';
import '../result_table_layout.dart';
import 'result_card_format.dart';
import 'result_card_marks_layout.dart';

/// One subject row of the result card marks table.
///
/// Shows only numbers the main result sheet already calculated. A failed
/// subject turns the whole row red so it can be found at a glance.
class ResultCardMarksRow extends StatelessWidget {
  const ResultCardMarksRow({
    super.key,
    required this.line,
    required this.subjectWidth,
    required this.showMcq,
    required this.showWritten,
    required this.showPractical,
  });

  final ResultCardSubjectLine line;
  final double subjectWidth;
  final bool showMcq;
  final bool showWritten;
  final bool showPractical;

  @override
  Widget build(BuildContext context) {
    final subject = line.subject;
    final mark = line.mark;
    final result = line.result;
    final color = (result != null && !result.passed) ? AppColors.error : null;

    Widget cell(
        String text,
        double width, {
          bool bold = false,
          bool start = false,
          bool divider = true,
        }) {
      return ResultTableCell(
        text,
        width: width,
        height: ResultTableLayout.rowHeight,
        textAlign: start ? TextAlign.start : TextAlign.center,
        bold: bold,
        color: color,
        showDivider: divider,
      );
    }

    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          cell(subject.name, subjectWidth, bold: true, start: true),
          cell(_format(subject.fullMarks), ResultCardMarksLayout.fullWidth),
          if (showMcq)
            cell(_component(subject.mcqMax, mark.mcq),
                ResultCardMarksLayout.componentWidth),
          if (showWritten)
            cell(_component(subject.writtenMax, mark.written),
                ResultCardMarksLayout.componentWidth),
          if (showPractical)
            cell(_component(subject.practicalMax, mark.practical),
                ResultCardMarksLayout.componentWidth),
          cell(_format(line.total), ResultCardMarksLayout.totalWidth,
              bold: true),
          cell(_format(line.highest), ResultCardMarksLayout.highestWidth),
          cell(result?.grade ?? '--', ResultCardMarksLayout.gradeWidth,
              bold: true),
          cell(
            result == null ? '--' : result.point.toStringAsFixed(2),
            ResultCardMarksLayout.pointWidth,
            divider: false,
          ),
        ],
      ),
    );
  }

  /// A component the subject has no maximum for, or one with no mark entered
  /// yet, shows "--". An entered 0 is a real score and stays "0".
  static String _component(num max, num? value) =>
      max <= 0 || value == null ? '--' : _format(value);

  /// Drops the decimal part for whole numbers (84.0 → 84).
  static String _format(num? value) => ResultCardFormat.number(value);
}
