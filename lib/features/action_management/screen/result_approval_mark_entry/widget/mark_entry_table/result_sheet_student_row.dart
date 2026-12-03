import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';

import '../../domain/models/class_result_sheet.dart';
import '../../domain/models/mark_edit.dart';
import 'result_sheet_cell.dart';
import 'result_sheet_layout.dart';
import 'result_sheet_mark_input.dart';
import 'result_sheet_style.dart';

/// One student's row. Subject cells show text in view mode and one input per
/// component in edit mode.
class ResultSheetStudentRow extends StatelessWidget {
  const ResultSheetStudentRow({
    super.key,
    required this.index,
    required this.student,
    required this.subjects,
    required this.layout,
    required this.isEditing,
    required this.onCellChanged,
  });

  final int index;
  final StudentClassResult student;
  final List<ResultSubject> subjects;
  final ResultSheetLayout layout;
  final bool isEditing;
  final MarkCellChanged onCellChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _textCell(ResultSheetLayout.slWidth, '${index + 1}'),
        _textCell(ResultSheetLayout.rollWidth, student.roll),
        _textCell(
          ResultSheetLayout.nameWidth,
          student.name,
          alignment: Alignment.centerLeft,
        ),
        for (var i = 0; i < subjects.length; i++)
          _subjectCell(subjects[i], layout.subjectWidths[i]),
        _textCell(
          ResultSheetLayout.totalWidth,
          ResultSheetStyle.formatMark(student.totalMarks),
          style: ResultSheetStyle.strong,
        ),
      ],
    );
  }

  Widget _subjectCell(ResultSubject subject, double width) {
    final mark = student.markFor(subject.classSubjectId);

    if (!isEditing || subject.components.isEmpty) {
      return _textCell(width, ResultSheetStyle.formatMark(mark.total));
    }

    return ResultSheetCell(
      width: width,
      height: ResultSheetLayout.rowHeight,
      child: Row(
        children: [
          for (final component in subject.components)
            Expanded(child: _input(subject, mark, component)),
        ],
      ),
    );
  }

  Widget _input(ResultSubject subject, SubjectMark mark, MarkComponent c) {
    final MarkCellKey key = (
    studentId: student.studentId,
    classSubjectId: subject.classSubjectId,
    component: c,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: ResultSheetMarkInput(
        key: ValueKey<MarkCellKey>(key),
        initialValue: _initialText(mark.valueOf(c)),
        max: subject.maxOf(c),
        onChanged: (text) => onCellChanged(key, text),
      ),
    );
  }

  Widget _textCell(
      double width,
      String text, {
        Alignment alignment = Alignment.center,
        TextStyle? style,
      }) {
    return ResultSheetCell(
      width: width,
      height: ResultSheetLayout.rowHeight,
      alignment: alignment,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style ?? ResultSheetStyle.cell,
      ),
    );
  }

  static String _initialText(num? value) {
    if (value == null) return '';
    return value % 1 == 0 ? value.toInt().toString() : value.toString();
  }
}
