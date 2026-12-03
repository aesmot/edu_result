import 'package:material_ui/material_ui.dart';

import '../../domain/models/class_result_sheet.dart';
import '../../domain/models/mark_edit.dart';
import 'result_sheet_cell.dart';
import 'result_sheet_layout.dart';
import 'result_sheet_style.dart';

/// Header row: SL, Roll, Name, one column per subject, and Total.
///
/// In edit mode each subject also shows its component labels (MCQ/25 …),
/// aligned with the input boxes underneath.
class ResultSheetHeaderRow extends StatelessWidget {
  const ResultSheetHeaderRow({
    super.key,
    required this.sheet,
    required this.layout,
    required this.isEditing,
  });

  final ClassResultSheet sheet;
  final ResultSheetLayout layout;
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _headerCell(ResultSheetLayout.slWidth, const Text('SL')),
        _headerCell(ResultSheetLayout.rollWidth, const Text('Roll')),
        _headerCell(
          ResultSheetLayout.nameWidth,
          const Text('Student Name'),
          alignment: Alignment.centerLeft,
        ),
        for (var i = 0; i < sheet.subjects.length; i++)
          _subjectCell(sheet.subjects[i], layout.subjectWidths[i]),
        _headerCell(
          ResultSheetLayout.totalWidth,
          Text(
            'Total\n(/${ResultSheetStyle.formatMark(sheet.fullMarks)})',
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _headerCell(
      double width,
      Widget child, {
        Alignment alignment = Alignment.center,
      }) {
    return ResultSheetCell(
      width: width,
      height: ResultSheetLayout.headerHeight,
      isHeader: true,
      alignment: alignment,
      child: DefaultTextStyle(style: ResultSheetStyle.header, child: child),
    );
  }

  Widget _subjectCell(ResultSubject subject, double width) {
    final showComponents = isEditing && subject.components.isNotEmpty;

    return _headerCell(
      width,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Fixed-height name box keeps the line below aligned everywhere.
          SizedBox(
            height: ResultSheetLayout.subjectNameHeight,
            child: Center(
              child: Text(
                subject.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (showComponents)
            Row(
              children: [
                for (final c in subject.components)
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${c.label}/${ResultSheetStyle.formatMark(subject.maxOf(c))}',
                        style: ResultSheetStyle.muted,
                      ),
                    ),
                  ),
              ],
            )
          else
            Text(
              '/${ResultSheetStyle.formatMark(subject.fullMarks)}',
              style: ResultSheetStyle.muted,
            ),
        ],
      ),
    );
  }
}
