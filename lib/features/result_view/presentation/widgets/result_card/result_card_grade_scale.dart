import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';
import 'package:result_management_system/features/action_management/screen/marks_grade_management/grade_calculation/providers/grade_scale_provider.dart';


/// Small "Marks | Grade" key printed beside the card header.
///
/// Reads the admin's saved grade scale, so editing it in Grade Setup updates
/// every open result card without extra wiring.
class ResultCardGradeScale extends ConsumerWidget {
  const ResultCardGradeScale({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Why: the card is still useful without the key, so loading and error
    // states hide it instead of replacing the whole card.
    final scales = ref.watch(gradeScaleProvider).value;
    if (scales == null || scales.isEmpty) return const SizedBox.shrink();

    // Highest band first, like a printed mark sheet.
    final sorted = [...scales]
      ..sort((a, b) => b.minMarks.compareTo(a.minMarks));

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          border: const TableBorder.symmetric(
            inside: BorderSide(color: AppColors.cardBorder),
          ),
          children: [
            // --- Header ---
            const TableRow(
              decoration: BoxDecoration(color: AppColors.primaryLight),
              children: [
                _GradeCell('Marks', isHeader: true),
                _GradeCell('Grade', isHeader: true),
                _GradeCell('GPA', isHeader: true),
              ],
            ),

            // --- One row per grade band ---
            for (final scale in sorted)
              TableRow(
                children: [
                  _GradeCell('${scale.minMarks} - ${scale.maxMarks}'),
                  _GradeCell(scale.grade, isBold: true),
                  _GradeCell(scale.gradePoint.toStringAsFixed(2)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// One centred cell of the grade key.
class _GradeCell extends StatelessWidget {
  const _GradeCell(this.text, {this.isHeader = false, this.isBold = false});

  final String text;
  final bool isHeader;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.textPrimary,
          fontWeight: (isHeader || isBold) ? FontWeight.w600 : null,
        ),
      ),
    );
  }
}
