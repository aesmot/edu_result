import 'package:material_ui/material_ui.dart';
import 'result_card_format.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';

/// Student name, class and roll in one bordered strip on the result card.
///
/// Purely presentational: the caller passes plain strings, so the same
/// values can be reused by the PDF without touching a provider.
class ResultCardStudentInfo extends StatelessWidget {
  const ResultCardStudentInfo({
    super.key,
    required this.name,
    required this.className,
    required this.roll,
  });

  final String name;
  final String className;
  final String roll;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      // Why: the name is the longest item, so it gets a line of its own; class
      // and roll are short and share the line below. Wrap lets them drop to
      // separate lines on a very narrow phone instead of overflowing.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // --- Name ---
          _InfoItem(label: 'নাম', value: name),
          const SizedBox(height: AppSpacing.xs),

          // --- Class and roll ---
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            children: [
              _InfoItem(
                label: 'শ্রেণী',
                value: ResultCardFormat.classOrdinal(className),
              ),
              _InfoItem(
                label: 'রোল',
                value: ResultCardFormat.banglaDigits(roll),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One "Label : value" pair; the value is bold so it stands out.
class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.label, required this.value});

  final String label;
  final String value;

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
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}