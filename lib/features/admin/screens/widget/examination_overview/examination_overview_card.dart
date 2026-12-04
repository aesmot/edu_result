
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/constant/app_spacing.dart';
import 'examination_progress_indicator.dart';

/// Displays the active examination and its academic year.
class ExaminationOverviewCard extends StatelessWidget {
  final String examinationName;
  final String academicYear;
  final bool isActive;
  final int completedClasses;
  final int totalClasses;

  const ExaminationOverviewCard({
    super.key,
    required this.examinationName,
    required this.academicYear,
    required this.isActive,
    required this.completedClasses,
    required this.totalClasses,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = totalClasses > 0
        ? (completedClasses / totalClasses).clamp(0.0, 1.0)
        : 0.0;

    final int pendingClasses =
    (totalClasses - completedClasses).clamp(0, totalClasses);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Examination heading and active status.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  Icons.event_note_rounded,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      examinationName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Academic Year $academicYear',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusLabel(isActive: isActive),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),
          const Divider(color: AppColors.border),
          const SizedBox(height: AppSpacing.md),

          // Marks entry progress summary.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Marks Entry Progress',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '$completedClasses / $totalClasses Classes',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          ExaminationProgressIndicator(
            completedClasses: completedClasses,
            totalClasses: totalClasses,
          ),
          const SizedBox(height: AppSpacing.md),

          // Completed and pending class counts.
          Row(
            children: [
              Expanded(
                child: _ProgressStatus(
                  label: 'Completed',
                  count: completedClasses,
                  color: AppColors.success,
                  icon: Icons.check_circle_rounded,
                ),
              ),
              Expanded(
                child: _ProgressStatus(
                  label: 'Pending',
                  count: pendingClasses,
                  color: AppColors.warning,
                  icon: Icons.pending_actions_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Displays the examination's current status.
class _StatusLabel extends StatelessWidget {
  final bool isActive;

  const _StatusLabel({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final Color statusColor =
    isActive ? AppColors.success : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: statusColor,
        ),
      ),
    );
  }
}

/// Displays one progress status item.
class _ProgressStatus extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _ProgressStatus({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: AppIconSize.sm),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            '$count $label',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
