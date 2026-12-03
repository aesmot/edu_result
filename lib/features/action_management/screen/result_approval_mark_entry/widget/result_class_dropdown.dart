import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';

import '../providers/result_class_provider.dart';
import 'result_dropdown_field.dart';

/// Displays available classes and reports the selected class ID.
class ResultClassDropdown extends ConsumerWidget {
  const ResultClassDropdown({
    super.key,
    required this.selectedClassId,
    required this.onChanged,
  });

  final int? selectedClassId;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classesAsync = ref.watch(resultClassesProvider);

    return classesAsync.when(
      loading: () => const ResultFieldLoading(),
      error: (error, stackTrace) => ResultFieldError(
        message: 'Failed to load classes',
        onRetry: () => ref.invalidate(resultClassesProvider),
      ),
      data: (classes) {
        if (classes.isEmpty) {
          return Text(
            'No classes found',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMuted,
            ),
          );
        }

        // Guard against a stale selection that is no longer in the list.
        final validId = classes.any((c) => c.classId == selectedClassId)
            ? selectedClassId
            : null;

        return ResultDropdownField<int>(
          label: 'Select Class',
          value: validId,
          onChanged: onChanged,
          items: [
            for (final cls in classes)
              DropdownMenuItem<int>(
                value: cls.classId,
                child: Text(cls.className, overflow: TextOverflow.ellipsis),
              ),
          ],
        );
      },
    );
  }
}
