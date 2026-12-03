import 'dart:math' as math;

import '../../domain/models/class_result_sheet.dart';
import '../../domain/models/mark_edit.dart';

/// Column and row dimensions of the result sheet.
///
/// In edit mode a subject column must fit one input per component, so widths
/// are computed per subject. Any spare width is shared equally so the table
/// always fills its card.
class ResultSheetLayout {
  const ResultSheetLayout._({
    required this.subjectWidths,
    required this.tableWidth,
  });

  // --- Fixed column widths ---
  static const double slWidth = 40;
  static const double rollWidth = 56;
  static const double nameWidth = 160;
  static const double totalWidth = 100;
  static const double minSubjectWidth = 110;

  /// Width reserved for one mark input in edit mode.
  static const double inputSlotWidth = 72;

  // --- Row heights ---
  static const double headerHeight = 76;
  static const double rowHeight = 48;
  static const double subjectNameHeight = 44;
  static const double inputHeight = 36;

  static const double _fixedWidth =
      slWidth + rollWidth + nameWidth + totalWidth;

  /// One width per subject, in the same order as the subjects list.
  final List<double> subjectWidths;

  /// Total table width (fixed columns + all subject columns).
  final double tableWidth;

  factory ResultSheetLayout.fit({
    required double availableWidth,
    required List<ResultSubject> subjects,
    required bool isEditing,
  }) {
    final base = [
      for (final subject in subjects)
        isEditing
            ? math.max(minSubjectWidth, subject.components.length * inputSlotWidth)
            : minSubjectWidth,
    ];

    final baseTotal = _fixedWidth + base.fold<double>(0, (a, b) => a + b);
    final extra = subjects.isEmpty
        ? 0.0
        : math.max(availableWidth - baseTotal, 0.0) / subjects.length;

    final widths = [for (final w in base) w + extra];

    return ResultSheetLayout._(
      subjectWidths: widths,
      tableWidth: _fixedWidth + widths.fold<double>(0, (a, b) => a + b),
    );
  }
}
