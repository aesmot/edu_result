import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';

/// Action button used by the result export toolbar (Print, Save PDF, ...).
///
/// A `null` [onPressed] or [isLoading] disables the button, so a slow export
/// cannot be triggered twice. While loading, the icon becomes a spinner.
class ExportButton extends StatelessWidget {
  const ExportButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isLoading = false,
    this.isPrimary = true,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isLoading;

  /// Filled style for the main action, outlined for secondary actions.
  final bool isPrimary;

  static const _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
  );

  @override
  Widget build(BuildContext context) {
    final handler = isLoading ? null : onPressed;
    final leading = isLoading
        ? SizedBox.square(
      dimension: AppIconSize.sm,
      child: CircularProgressIndicator(strokeWidth: AppSpacing.xs / 2),
    )
        : Icon(icon, size: AppIconSize.sm);

    return isPrimary
        ? FilledButton.icon(
      onPressed: handler,
      icon: leading,
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        shape: _shape,
      ),
    )
        : OutlinedButton.icon(
      onPressed: handler,
      icon: leading,
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        shape: _shape,
      ),
    );
  }
}
