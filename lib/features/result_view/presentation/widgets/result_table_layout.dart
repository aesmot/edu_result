import 'package:result_management_system/core/constant/app_spacing.dart';

/// Shared size constants for the class result table.
///
/// Kept in one place so the header, rows and scroll container always agree
/// on column widths and row heights.
class ResultTableLayout {
  ResultTableLayout._();

  // --- Column widths (cell padding is included) ---
  static const double rollWidth = 56;
  static const double nameWidth = 180;
  static const double subjectWidth = 96;
  static const double totalWidth = 80;
  static const double gpaWidth = 64;
  static const double gradeWidth = 64;
  static const double resultWidth = 80;
  static const double meritWidth = 64;

  // --- Heights (fixed so vertical dividers line up in every row) ---
  static const double headerHeight = AppSpacing.xxl + AppSpacing.sm;
  static const double rowHeight = AppSpacing.xxl;

  /// Total table width for a class with [subjectCount] subject columns.
  static double tableWidth(int subjectCount) =>
      rollWidth +
          nameWidth +
          subjectCount * subjectWidth +
          totalWidth +
          gpaWidth +
          gradeWidth +
          resultWidth +
          meritWidth;
}
