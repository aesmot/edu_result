import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';

/// Column sizing of the result card marks table.
///
/// Number columns have a fixed width because their content is short. The
/// subject column is sized from the longest subject name: a long name widens
/// it and short names keep it narrow.
abstract final class ResultCardMarksLayout {
  /// Longest the subject column may grow. A longer name wraps to two lines
  /// instead of stretching the whole table.
  static const double maxSubjectWidth = 320;

  static const double fullWidth = 64;
  static const double componentWidth = 72;
  static const double totalWidth = 72;
  static const double highestWidth = 80;
  static const double gradeWidth = 64;
  static const double pointWidth = 64;

  /// Width of every column except the subject column, for a class that shows
  /// [componentCount] of the MCQ / Written / Practical columns.
  static double fixedWidth(int componentCount) =>
      fullWidth +
          componentCount * componentWidth +
          totalWidth +
          highestWidth +
          gradeWidth +
          pointWidth;

  /// Subject column width that fits the longest of [names] on one line.
  ///
  /// Measured with the bold body style `ResultTableCell` draws, so a name
  /// only wraps when it is longer than [maxSubjectWidth]. If that cell style
  /// changes, change the style here too.
  static double subjectWidthFor(Iterable<String> names, TextScaler textScaler) {
    final style = AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600);

    var widest = 0.0;
    for (final name in names) {
      final painter = TextPainter(
        text: TextSpan(text: name, style: style),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }

    // Why: the cell pads both sides and draws a 1px divider. The extra
    // AppSpacing.xs absorbs the divider and font rounding, so a name that
    // just fits never wraps by accident.
    final width = widest.ceilToDouble() + 2 * AppSpacing.sm + AppSpacing.xs;
    return math.min(width, maxSubjectWidth);
  }
}
