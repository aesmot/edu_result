import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';

/// A single fixed-size cell of the class result table.
///
/// Text is centered by default; pass [textAlign] as [TextAlign.start] for
/// left-aligned columns such as the student name. [height] must be the same
/// for every cell in a line, otherwise the vertical dividers will not line up.
class ResultTableCell extends StatelessWidget {
  const ResultTableCell(
      this.text, {
        super.key,
        required this.width,
        required this.height,
        this.textAlign = TextAlign.center,
        this.bold = false,
        this.color,
        this.showDivider = true,
        this.dividerColor = AppColors.border,
      });

  final String text;
  final double width;
  final double height;
  final TextAlign textAlign;
  final bool bold;

  /// Text colour; falls back to [AppColors.textPrimary].
  final Color? color;

  /// Draws a vertical divider on the right edge. Set to false for the
  /// last cell of a line.
  final bool showDivider;
  final Color dividerColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: textAlign == TextAlign.start
          ? Alignment.centerLeft
          : Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(right: BorderSide(color: dividerColor))
            : null,
      ),
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
        style: AppTypography.bodySmall.copyWith(
          color: color ?? AppColors.textPrimary,
          fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }
}
