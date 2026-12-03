import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';

/// A single fixed-size table cell with right and bottom dividers.
///
/// Header and body both use this widget so widths can never drift apart.
class ResultSheetCell extends StatelessWidget {
  const ResultSheetCell({
    super.key,
    required this.width,
    required this.height,
    required this.child,
    this.isHeader = false,
    this.alignment = Alignment.center,
  });

  final double width;
  final double height;
  final Widget child;
  final bool isHeader;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: isHeader ? AppColors.primaryLight : AppColors.cardBackground,
        border: const Border(
          right: BorderSide(color: AppColors.border),
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: child,
    );
  }
}
