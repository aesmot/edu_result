import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';

import '../result_table_cell.dart';
import '../result_table_layout.dart';
import 'result_card_marks_layout.dart';

/// Gradient header row of the result card marks table.
///
/// Component columns (MCQ / Written / Practical) are shown only when the
/// class has a maximum for them, matching `ResultCardMarksRow`.
class ResultCardMarksHeader extends StatelessWidget {
  const ResultCardMarksHeader({
    super.key,
    required this.subjectWidth,
    required this.showMcq,
    required this.showWritten,
    required this.showPractical,
  });

  final double subjectWidth;
  final bool showMcq;
  final bool showWritten;
  final bool showPractical;

  @override
  Widget build(BuildContext context) {
    Widget cell(
        String text,
        double width, {
          bool start = false,
          bool divider = true,
        }) {
      return ResultTableCell(
        text,
        width: width,
        height: ResultTableLayout.headerHeight,
        textAlign: start ? TextAlign.start : TextAlign.center,
        bold: true,
        color: Colors.white,
        showDivider: divider,
        dividerColor: Colors.white30,
      );
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.tblHeadingStart, AppColors.tblHeadingEnd],
        ),
      ),
      child: Row(
        children: [
          cell('Subject', subjectWidth, start: true),
          cell('Full', ResultCardMarksLayout.fullWidth),
          if (showMcq) cell('MCQ', ResultCardMarksLayout.componentWidth),
          if (showWritten) cell('Written', ResultCardMarksLayout.componentWidth),
          if (showPractical)
            cell('Practical', ResultCardMarksLayout.componentWidth),
          cell('Total', ResultCardMarksLayout.totalWidth),
          cell('Highest', ResultCardMarksLayout.highestWidth),
          cell('Grade', ResultCardMarksLayout.gradeWidth),
          cell('Point', ResultCardMarksLayout.pointWidth, divider: false),
        ],
      ),
    );
  }
}
