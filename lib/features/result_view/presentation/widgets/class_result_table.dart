import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/features/action_management/screen/result_approval_mark_entry/domain/models/class_result_sheet.dart';

import '../../domain/models/class_result_summary.dart';
import 'result_table_header.dart';
import 'result_table_layout.dart';
import 'result_table_row.dart';

/// Class result table: subject totals, grand total, GPA, grade, Pass/Fail
/// and merit.
///
/// Scrolls horizontally with a visible scrollbar; the rows scroll vertically
/// under a fixed header. Mouse drag is enabled explicitly because Flutter
/// disables it by default on desktop and web.
class ClassResultTable extends StatefulWidget {
  const ClassResultTable({
    super.key,
    required this.subjects,
    required this.rows,
    this.onStudentTap,
  });

  final List<ResultSubject> subjects;
  final List<StudentResultRow> rows;

  /// Called with the student's id when a student name is tapped; names are
  /// not clickable when this is `null`.
  final ValueChanged<int>? onStudentTap;

  @override
  State<ClassResultTable> createState() => _ClassResultTableState();
}

class _ClassResultTableState extends State<ClassResultTable> {
  /// Table height limit as a fraction of the screen height.
  static const double _maxHeightFactor = 0.65;

  final ScrollController _horizontalController = ScrollController();

  @override
  void dispose() {
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Hug the table width and center it, so a wide window leaves equal space
    // on both sides instead of pushing the table to the left edge.
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ResultTableLayout.tableWidth(widget.subjects.length),
        ),
        child: _buildCard(context),
      ),
    );
  }

  /// Bordered card holding the scrollable header + rows.
  Widget _buildCard(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * _maxHeightFactor;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: PointerDeviceKind.values.toSet(),
            ),
            child: Scrollbar(
              controller: _horizontalController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _horizontalController,
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: ResultTableLayout.tableWidth(widget.subjects.length),
                  child: Column(
                    children: [
                      // --- Header (fixed) ---
                      ResultTableHeader(subjects: widget.subjects),

                      // --- Rows (vertical scroll) ---
                      Expanded(
                        child: ListView.builder(
                          primary: false,
                          itemCount: widget.rows.length,
                          itemBuilder: (context, index) {
                            final row = widget.rows[index];
                            final onTap = widget.onStudentTap;
                            return ResultTableRow(
                              row: row,
                              subjects: widget.subjects,
                              // Why: `onTap` is copied to a local so Dart can
                              // null-check it; a widget field cannot be promoted.
                              onNameTap: onTap == null
                                  ? null
                                  : () => onTap(row.student.studentId),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
