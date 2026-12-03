import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/features/action_management/screen/result_approval_mark_entry/domain/models/class_result_sheet.dart';

import '../../domain/models/class_result_summary.dart';
import 'result_table_cell.dart';
import 'result_table_layout.dart';

/// One student's row in the class result table.
///
/// Subject columns follow [subjects], matching `ResultTableHeader`.
class ResultTableRow extends StatelessWidget {
  const ResultTableRow({
    super.key,
    required this.row,
    required this.subjects,
    this.onNameTap,
  });

  final StudentResultRow row;
  final List<ResultSubject> subjects;

  /// Called when the student name is tapped; the name is not clickable
  /// when this is `null`.
  final VoidCallback? onNameTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          _BodyCell(row.student.roll, ResultTableLayout.rollWidth),
          _BodyCell(
            row.student.name,
            ResultTableLayout.nameWidth,
            bold: true,
            textAlign: TextAlign.start,
            onTap: onNameTap,
          ),
          for (final subject in subjects)
            _BodyCell(
              _format(row.student.markFor(subject.classSubjectId).total),
              ResultTableLayout.subjectWidth,
            ),
          _BodyCell(_format(row.total), ResultTableLayout.totalWidth,
              bold: true),
          _BodyCell(row.gpa.toStringAsFixed(2), ResultTableLayout.gpaWidth),
          _BodyCell(
            row.grade,
            ResultTableLayout.gradeWidth,
            bold: true,
            color: row.passed ? null : AppColors.error,
          ),
          _BodyCell(
            row.passed ? 'Pass' : 'Fail',
            ResultTableLayout.resultWidth,
            bold: true,
            color: row.passed ? AppColors.success : AppColors.error,
          ),
          _BodyCell(
            row.merit?.toString() ?? '--',
            ResultTableLayout.meritWidth,
            showDivider: false,
          ),
        ],
      ),
    );
  }

  /// Drops the decimal part for whole numbers (84.0 → 84).
  static String _format(num? value) {
    if (value == null) return '--';
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
  }
}

/// Body cell with the shared row height and default divider.
///
/// Pass [onTap] to make the cell clickable (used for the student name).
class _BodyCell extends StatelessWidget {
  const _BodyCell(
      this.text,
      this.width, {
        this.bold = false,
        this.color,
        this.textAlign = TextAlign.center,
        this.showDivider = true,
        this.onTap,
      });

  final String text;
  final double width;
  final bool bold;
  final Color? color;
  final TextAlign textAlign;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cell = ResultTableCell(
      text,
      width: width,
      height: ResultTableLayout.rowHeight,
      textAlign: textAlign,
      bold: bold,
      color: color,
      showDivider: showDivider,
    );
    if (onTap == null) return cell;

    // Why: the table card has an opaque background, which would hide the
    // ripple of a plain InkWell. A transparent Material right above the
    // cell keeps the hover/tap feedback visible.
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, child: cell),
    );
  }
}
