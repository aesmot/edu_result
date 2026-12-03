import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constant/app_colors.dart';
import '../providers/examination_providers.dart';
import '../domain/models/examination_model.dart';

class ExaminationDropdown extends ConsumerWidget {
  final String? selectedExaminationId;
  final ValueChanged<ExaminationModel?> onChanged;

  const ExaminationDropdown({
    super.key,
    required this.selectedExaminationId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('[ExaminationDropdown] build called');
    final examinationsAsync = ref.watch(examinationsProvider);

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color, width: width),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.school_outlined,
              size: 20,
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            const Text(
              'Select Examination',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        examinationsAsync.when(
          loading: () => ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: const LinearProgressIndicator(
              minHeight: 4,
              color: AppColors.primary,
              backgroundColor: AppColors.primaryLight,
            ),
          ),
          error: (error, stackTrace) => Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.error.withValues(alpha:0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: AppColors.error),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Failed to load examinations.',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                  ),
                  onPressed: () => ref.invalidate(examinationsProvider),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
          data: (examinations) {
            if (examinations.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.toggleBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.textSecondary),
                    SizedBox(width: 8),
                    Text(
                      'No examinations available.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              );
            }

            final validSelectedId =
                examinations.any((exam) => exam.id == selectedExaminationId)
                ? selectedExaminationId
                : null;

            return DropdownButtonFormField<String>(
              initialValue: validSelectedId,
              isExpanded: true,
              borderRadius: BorderRadius.circular(12),
              dropdownColor: AppColors.cardBackground,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.primary,
              ),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                hintText: 'Choose an examination',
                hintStyle: const TextStyle(color: AppColors.textMuted),
                prefixIcon: const Icon(
                  Icons.assignment_outlined,
                  color: AppColors.primary,
                ),
                filled: true,
                fillColor: AppColors.primaryLight,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
                border: border(AppColors.primarySoft, 1.2),
                enabledBorder: border(AppColors.primarySoft, 1.2),
                focusedBorder: border(AppColors.primary, 2),
              ),
              items: examinations.map((exam) {
                return DropdownMenuItem<String>(
                  value: exam.id,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          exam.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.primarySoft),
                        ),
                        child: Text(
                          '${exam.academicYear}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (id) {
                ExaminationModel? selectedExam;

                for (final exam in examinations) {
                  if (exam.id == id) {
                    selectedExam = exam;
                    break;
                  }
                }

                onChanged(selectedExam);
              },
            );
          },
        ),
      ],
    );
  }
}
