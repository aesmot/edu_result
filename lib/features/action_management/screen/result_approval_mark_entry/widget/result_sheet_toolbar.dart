import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';
import 'package:result_management_system/shared/widgets/app_snackbar.dart';

import '../domain/models/class_result_sheet.dart';
import '../domain/models/mark_edit.dart';
import '../providers/result_edit_provider.dart';

/// Progress summary on the left; Edit / Cancel / Save actions on the right.
class ResultSheetToolbar extends ConsumerWidget {
  const ResultSheetToolbar({
    super.key,
    required this.sheet,
    required this.examinationId,
  });

  final ClassResultSheet sheet;
  final String examinationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edit = ref.watch(resultEditProvider);
    final notifier = ref.read(resultEditProvider.notifier);

    return Row(
      children: [
        Expanded(
          child: Text(
            '${sheet.completedEntries} of ${sheet.totalEntries} entries complete',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        if (!edit.isEditing)
          OutlinedButton.icon(
            onPressed: notifier.startEditing,
            icon: const Icon(Icons.edit_outlined, size: AppIconSize.sm),
            label: const Text('Edit Marks'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              backgroundColor: AppColors.primaryLight,
              side: const BorderSide(color: AppColors.primarySoft),
            ),
          )
        else ...[
          TextButton(
            onPressed: edit.isSaving ? null : notifier.cancel,
            child: const Text('Cancel'),
          ),
          const SizedBox(width: AppSpacing.sm),
          FilledButton.icon(
            onPressed: edit.isSaving ? null : () => _save(context, ref),
            icon: edit.isSaving
                ? const SizedBox.square(
              dimension: AppIconSize.sm,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.save_outlined, size: AppIconSize.sm),
            label: const Text('Save Marks'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          ),
        ],
      ],
    );
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final outcome = await ref
        .read(resultEditProvider.notifier)
        .save(sheet: sheet, examinationId: examinationId);

    if (!context.mounted) return;
    AppSnackbar.show(context, outcome.message, isError: !outcome.ok);
  }
}
