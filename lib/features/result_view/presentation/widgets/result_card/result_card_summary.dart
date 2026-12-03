import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';

import '../../../domain/models/result_card_data.dart';
import 'result_card_format.dart';

/// Overall result of the student: total, GPA, grade, pass/fail and merit.
///
/// Shows the values the main result sheet already calculated; nothing is
/// recalculated here.
class ResultCardSummary extends StatelessWidget {
  const ResultCardSummary({super.key, required this.data});

  final ResultCardData data;

  @override
  Widget build(BuildContext context) {
    final row = data.row;
    final merit = row.merit;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Total, GPA, grade and result ---
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: [
              _SummaryItem(
                label: 'Total Marks',
                value: ResultCardFormat.number(row.total),
              ),
              _SummaryItem(label: 'GPA', value: row.gpa.toStringAsFixed(2)),
              _SummaryItem(
                label: 'Grade',
                value: row.grade,
                color: row.passed ? null : AppColors.error,
              ),
              _ResultBadge(passed: row.passed),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // --- Merit (failed students have none) ---
          _SummaryItem(
            label: 'Merit Position',
            value: merit == null ? '--' : '$merit out of ${data.totalStudents}',
          ),
        ],
      ),
    );
  }
}

/// One "Label : value" pair; the value is bold so it stands out.
class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.label, required this.value, this.color});

  final String label;
  final String value;

  /// Value colour; falls back to [AppColors.textPrimary].
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label : ',
            style: AppTypography.bodyMedium
                .copyWith(color: AppColors.textSecondary),
          ),
          TextSpan(
            text: value,
            style: AppTypography.bodyMedium.copyWith(
              color: color ?? AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Green "Pass" or red "Fail" badge, worded like the main result table.
class _ResultBadge extends StatelessWidget {
  const _ResultBadge({required this.passed});

  final bool passed;

  @override
  Widget build(BuildContext context) {
    final color = passed ? AppColors.success : AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color),
      ),
      child: Text(
        passed ? 'Pass' : 'Fail',
        style: AppTypography.bodyMedium
            .copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
