import 'package:material_ui/material_ui.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/constant/app_spacing.dart';

/// Displays subject-wise examination performance with horizontal progress bars.
class SubjectPerformance extends StatelessWidget {
  final List<SubjectPerformanceData> subjects;

  const SubjectPerformance({
    super.key,
    required this.subjects,
  });

  @override
  Widget build(BuildContext context) {
    if (subjects.isEmpty) {
      return const _EmptySubjectPerformanceState();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Book icon + Subject Performance
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(
                child: Text(
                  'Subject Performance',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Subject rows
          ...List.generate(subjects.length, (index) {
            final item = subjects[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == subjects.length - 1 ? 0 : 12,
              ),
              child: _SubjectPerformanceRow(data: item),
            );
          }),
        ],
      ),
    );
  }
}

/// Holds performance data for a single subject.
class SubjectPerformanceData {
  final String subjectName;
  final double percentage;

  const SubjectPerformanceData({
    required this.subjectName,
    required this.percentage,
  });

  double get clampedPercentage => percentage.clamp(0.0, 100.0);
}

/// Renders one subject row with name, horizontal bar, and percentage value.
class _SubjectPerformanceRow extends StatelessWidget {
  final SubjectPerformanceData data;

  const _SubjectPerformanceRow({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final double pct = data.clampedPercentage;
    final double fraction = pct / 100.0;

    // 90% and above -> green (success), below 90% -> blue
    final Color barColor =
    pct >= 90 ? AppColors.success : const Color(0xFF3B82F6);

    return Row(
      children: [
        // Subject name on the left
        SizedBox(
          width: 135,
          child: Text(
            data.subjectName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),

        // Horizontal progress bar in the middle
        Expanded(
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.border.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(999),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: fraction,
              child: Container(
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),

        // Percentage label on the right
        SizedBox(
          width: 38,
          child: Text(
            '${pct.round()}%',
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Displays a fallback message when no subject data is provided.
class _EmptySubjectPerformanceState extends StatelessWidget {
  const _EmptySubjectPerformanceState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: Text(
          'No subject performance data available.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}