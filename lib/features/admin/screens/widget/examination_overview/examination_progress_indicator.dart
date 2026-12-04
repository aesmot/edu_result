
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/constant/app_spacing.dart';

/// Displays examination mark-entry progress.
class ExaminationProgressIndicator extends StatelessWidget {
  final int completedClasses;
  final int totalClasses;

  const ExaminationProgressIndicator({
    super.key,
    required this.completedClasses,
    required this.totalClasses,
  });

  @override
  Widget build(BuildContext context) {
    final int safeTotal = totalClasses < 0 ? 0 : totalClasses;
    final int safeCompleted = completedClasses
        .clamp(0, safeTotal)
        .toInt();

    final int pendingClasses = safeTotal - safeCompleted;

    final double progress = safeTotal > 0
        ? safeCompleted / safeTotal
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Marks Entry Progress',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$safeCompleted / $safeTotal Classes',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 9,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation<Color>(
              AppColors.primary,
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        Row(
          children: [
            _ProgressLegend(
              color: AppColors.success,
              label: 'Completed: $safeCompleted',
            ),
            const Spacer(),
            _ProgressLegend(
              color: AppColors.warning,
              label: 'Pending: $pendingClasses',
            ),
          ],
        ),
      ],
    );
  }
}

/// Displays a progress status label with its indicator color.
class _ProgressLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _ProgressLegend({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
