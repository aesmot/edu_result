import 'package:material_ui/material_ui.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/constant/app_spacing.dart';

/// Displays key examination result statistics in a compact single-row layout.
class ExamAnalyticsSummary extends StatelessWidget {
  final int totalStudents;
  final int passedStudents;
  final int failedStudents;

  const ExamAnalyticsSummary({
    super.key,
    required this.totalStudents,
    required this.passedStudents,
    required this.failedStudents,
  });

  @override
  Widget build(BuildContext context) {
    final double passRate = totalStudents > 0
        ? (passedStudents / totalStudents * 100).clamp(0.0, 100.0)
        : 0.0;

    return Row(
      children: [
        Expanded(
          child: _SummaryItem(
            label: 'Total',
            value: totalStudents.toString(),
            icon: Icons.people_alt_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _SummaryItem(
            label: 'Passed',
            value: passedStudents.toString(),
            icon: Icons.check_circle_rounded,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _SummaryItem(
            label: 'Failed',
            value: failedStudents.toString(),
            icon: Icons.cancel_rounded,
            color: AppColors.error,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _SummaryItem(
            label: 'Pass Rate',
            value: '${passRate.toStringAsFixed(1)}%',
            icon: Icons.emoji_events_rounded,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

/// Renders a compact summary item inside a single row.
/// Renders a compact summary item with the icon on the left inside a single row.
class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: color.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: 22,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}