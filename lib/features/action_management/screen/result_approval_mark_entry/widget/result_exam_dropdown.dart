import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';
import 'package:result_management_system/features/examination/providers/examination_providers.dart';

import 'result_dropdown_field.dart';

/// Displays active examinations and reports the selected examination ID.
class ResultExamDropdown extends ConsumerWidget {
  const ResultExamDropdown({
    super.key,
    required this.selectedExamId,
    required this.onChanged,
  });

  final String? selectedExamId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examsAsync = ref.watch(examinationsProvider);

    return examsAsync.when(
      loading: () => const ResultFieldLoading(),
      error: (error, stackTrace) => ResultFieldError(
        message: 'Failed to load exams',
        onRetry: () => ref.invalidate(examinationsProvider),
      ),
      data: (exams) {
        if (exams.isEmpty) {
          return Text(
            'No active examinations found',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMuted,
            ),
          );
        }

        final validId = exams.any((e) => e.id == selectedExamId)
            ? selectedExamId
            : null;

        return ResultDropdownField<String>(
          label: 'Select Exam',
          value: validId,
          onChanged: onChanged,
          items: [
            for (final exam in exams)
              DropdownMenuItem<String>(
                value: exam.id,
                child: Text(
                  '${exam.name} (${exam.academicYear})',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        );
      },
    );
  }
}
