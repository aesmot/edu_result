import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';
import 'package:flutter/painting.dart';

/// Text styles and number formatting shared by all result sheet widgets.
abstract final class ResultSheetStyle {
  static final TextStyle header = AppTypography.bodySmall.copyWith(
    color: AppColors.textPrimary,
    fontWeight: FontWeight.w600,
  );

  static final TextStyle cell = AppTypography.bodySmall.copyWith(
    color: AppColors.textPrimary,
  );

  static final TextStyle strong = cell.copyWith(fontWeight: FontWeight.w600);

  static final TextStyle muted = cell.copyWith(color: AppColors.textSecondary);

  /// `null` renders as `--` (not entered); whole numbers drop the decimal.
  static String formatMark(num? value) {
    if (value == null) return '--';
    return value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(1);
  }
}
