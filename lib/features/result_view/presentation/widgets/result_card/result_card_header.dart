import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';
import 'package:result_management_system/features/institution/domain/models/institution_info.dart';

/// Top block of the result card: institution, card title and exam.
///
/// Purely presentational. The caller passes [institution] (it is `null` until
/// an admin has entered the details) so this widget never reads a provider.
class ResultCardHeader extends StatelessWidget {
  const ResultCardHeader({
    super.key,
    required this.institution,
    required this.examLabel,
  });

  final InstitutionInfo? institution;
  final String examLabel;

  @override
  Widget build(BuildContext context) {
    final info = institution;

    return Column(
      children: [
        // --- Institution ---
        Text(
          info?.name ?? 'Institution details not set',
          textAlign: TextAlign.center,
          style: info == null
              ? AppTypography.h3.copyWith(color: AppColors.textSecondary)
              : AppTypography.h2,
        ),
        if (info != null && info.address.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            info.address,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall
                .copyWith(color: AppColors.textSecondary),
          ),
        ],
        const SizedBox(height: AppSpacing.md),

        // --- Card title ---
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Text(
            'Academic Transcript',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // --- Exam ---
        Text(
          examLabel,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium
              .copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }
}
