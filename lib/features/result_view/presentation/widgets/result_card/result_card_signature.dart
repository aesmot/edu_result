import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';

/// Three signature slots at the bottom of the result card.
///
/// Only the principal's name is known (from the institution settings); the
/// class teacher and the head of the exam department sign by hand, so their
/// slots show just the line and the title.
class ResultCardSignature extends StatelessWidget {
  const ResultCardSignature({super.key, this.principalName});

  /// Printed above the "Principal" title when not empty.
  final String? principalName;

  @override
  Widget build(BuildContext context) {
    final principal = principalName?.trim();

    return Padding(
      // Why: the gap above the line is the room left for the actual signature.
      padding: const EdgeInsets.only(top: AppSpacing.xxl+ AppSpacing.lg),
      child: Row(

        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Expanded(child: _SignatureSlot(title: 'Class Teacher')),
          const Expanded(child: _SignatureSlot(title: 'Head of Exam Dept.')),
          Expanded(
            child: _SignatureSlot(
              title: 'Principal',
              name: (principal == null || principal.isEmpty) ? null : principal,
            ),
          ),
        ],
      ),
    );
  }
}

/// One signature line with an optional name and a title under it.
class _SignatureSlot extends StatelessWidget {
  const _SignatureSlot({required this.title, this.name});

  final String title;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final printedName = name;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.textSecondary)),
        ),
        child: Column(
          children: [
            if (printedName != null)
              Text(
                printedName,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall
                  .copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
