import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';

import '../../domain/models/class_result_sheet.dart';
import 'result_sheet_header_row.dart';
import 'result_sheet_layout.dart';
import 'result_sheet_mark_input.dart';
import 'result_sheet_student_row.dart';

/// Shows every subject's marks for every student of one class side by side.
///
/// Header and rows live in ONE horizontal scroll view and share the same
/// [ResultSheetLayout], so they always align and scroll together.
class ResultSheetTable extends StatefulWidget {
  const ResultSheetTable({
    super.key,
    required this.sheet,
    required this.isEditing,
    required this.onCellChanged,
  });

  final ClassResultSheet sheet;
  final bool isEditing;
  final MarkCellChanged onCellChanged;

  @override
  State<ResultSheetTable> createState() => _ResultSheetTableState();
}

class _ResultSheetTableState extends State<ResultSheetTable> {
  final ScrollController _horizontalController = ScrollController();

  @override
  void dispose() {
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sheet = widget.sheet;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final layout = ResultSheetLayout.fit(
              availableWidth: constraints.maxWidth,
              subjects: sheet.subjects,
              isEditing: widget.isEditing,
            );

            return Scrollbar(
              controller: _horizontalController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _horizontalController,
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: layout.tableWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // --- Header ---
                      ResultSheetHeaderRow(
                        sheet: sheet,
                        layout: layout,
                        isEditing: widget.isEditing,
                      ),

                      // --- Body ---
                      for (var i = 0; i < sheet.students.length; i++)
                        ResultSheetStudentRow(
                          index: i,
                          student: sheet.students[i],
                          subjects: sheet.subjects,
                          layout: layout,
                          isEditing: widget.isEditing,
                          onCellChanged: widget.onCellChanged,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
