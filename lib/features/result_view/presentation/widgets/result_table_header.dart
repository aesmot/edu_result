import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';

import 'package:result_management_system/features/action_management/screen/result_approval_mark_entry/domain/models/class_result_sheet.dart';
import 'result_table_cell.dart';
import 'result_table_layout.dart';

/// Gradient header row of the class result table.
///
/// Subject columns come from [subjects], so the header always matches the
/// columns built by `ResultTableRow`.
class ResultTableHeader extends StatelessWidget {
  const ResultTableHeader({super.key, required this.subjects});

  final List<ResultSubject> subjects;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.tblHeadingStart, AppColors.tblHeadingEnd],
        ),
      ),
      child: Row(
        children: [
          const _HeaderCell('Roll', ResultTableLayout.rollWidth),
          const _HeaderCell(
            'Student Name',
            ResultTableLayout.nameWidth,
            textAlign: TextAlign.start,
          ),
          for (final subject in subjects)
            _HeaderCell(subject.name, ResultTableLayout.subjectWidth),
          const _HeaderCell('Total', ResultTableLayout.totalWidth),
          const _HeaderCell('GPA', ResultTableLayout.gpaWidth),
          const _HeaderCell('Grade', ResultTableLayout.gradeWidth),
          const _HeaderCell('Result', ResultTableLayout.resultWidth),
          const _HeaderCell(
            'Merit',
            ResultTableLayout.meritWidth,
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

/// White, bold header cell with a translucent divider.
class _HeaderCell extends StatelessWidget {
  const _HeaderCell(
      this.text,
      this.width, {
        this.textAlign = TextAlign.center,
        this.showDivider = true,
      });

  final String text;
  final double width;
  final TextAlign textAlign;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return ResultTableCell(
      text,
      width: width,
      height: ResultTableLayout.headerHeight,
      textAlign: textAlign,
      bold: true,
      color: Colors.white,
      showDivider: showDivider,
      dividerColor: Colors.white30,
    );
  }
}
