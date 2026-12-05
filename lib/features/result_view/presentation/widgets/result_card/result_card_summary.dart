import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';

import '../../../domain/models/result_card_data.dart';
import 'result_card_format.dart';

/// Overall result of the student: total, GPA, grade, pass/fail and merit.
///
/// Shows the values the main result sheet already calculated; nothing is
/// recalculated here. Labels and digits are Bangla to match the rest of the
/// card; the letter grade stays as the grade scale defines it. GPA, grade and
/// the pass/fail word sit in boxes so the result stands out at a glance.
class ResultCardSummary extends StatelessWidget {
  const ResultCardSummary({super.key, required this.data});

  final ResultCardData data;

  @override
  Widget build(BuildContext context) {
    final row = data.row;
    final merit = row.merit;

    // Why two colours: GPA and grade are information (primary, or red for a
    // failure); only the pass/fail word is green.
    final scoreColor = row.passed ? AppColors.primary : AppColors.error;
    final resultColor = row.passed ? AppColors.success : AppColors.error;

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
                label: 'মোট নম্বর',
                value: ResultCardFormat.banglaDigits(
                  ResultCardFormat.number(row.total),
                ),
              ),
              _SummaryBadge(
                label: 'জিপিএ',
                value: ResultCardFormat.banglaDigits(
                  row.gpa.toStringAsFixed(2),
                ),
                color: scoreColor,
              ),
              _SummaryBadge(
                label: 'গ্রেড',
                value: row.grade,
                color: scoreColor,
              ),
              _SummaryBadge(
                value: row.passed ? 'উত্তীর্ণ' : 'অনুত্তীর্ণ',
                color: resultColor,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // --- Merit (failed students have none) ---
          _SummaryItem(
            label: 'মেধা স্থান',
            value: merit == null
                ? '--'
                : '${ResultCardFormat.banglaDigits('${data.totalStudents}')} '
                'জনের মধ্যে ${ResultCardFormat.ordinal(merit)}',
          ),
        ],
      ),
    );
  }
}

/// One "Label : value" pair; the value is bold so it stands out.
class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label : ',
            style: AppTypography.bodyLarge
                .copyWith(color: AppColors.textSecondary),
          ),
          TextSpan(
            text: value,
            style: AppTypography.bodyLarge.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// A boxed value in [color]: "label : value", or just the value when there is
/// no [label] (used for the pass/fail word).
class _SummaryBadge extends StatelessWidget {
  const _SummaryBadge({required this.value, required this.color, this.label});

  final String? label;
  final String value;

  /// Border and value colour.
  final Color color;

  @override
  Widget build(BuildContext context) {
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
      child: Text.rich(
        TextSpan(
          children: [
            if (label != null)
              TextSpan(
                text: '$label : ',
                style: AppTypography.bodyLarge
                    .copyWith(color: AppColors.textSecondary),
              ),
            TextSpan(
              text: value,
              style: AppTypography.bodyLarge
                  .copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}