import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';
import 'package:result_management_system/shared/widgets/app_snackbar.dart';

import '../domain/models/class_result_sheet.dart';
import '../providers/result_edit_provider.dart';
import '../providers/result_filter_provider.dart';
import '../providers/result_provider.dart';
import 'mark_entry_table/result_sheet_table.dart';
import 'result_publish_bar.dart';
import 'result_sheet_toolbar.dart';

/// Handles loading / error / empty / data states of the admin result sheet.
class ResultSheetSection extends ConsumerWidget {
  const ResultSheetSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sheetAsync = ref.watch(classResultSheetProvider);

    return sheetAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            error.toString(),
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
          TextButton(
            onPressed: () => ref.invalidate(classResultSheetProvider),
            child: const Text('Retry'),
          ),
        ],
      ),
      data: (sheet) {
        if (sheet == null) {
          return const _Hint('Select an exam and a class to view marks.');
        }
        if (sheet.students.isEmpty) {
          return const _Hint('No active students found in this class.');
        }
        if (sheet.subjects.isEmpty) {
          return const _Hint('No subjects are assigned to this class yet.');
        }
        return _SheetContent(sheet: sheet);
      },
    );
  }
}

/// Toolbar + table + publish bar for a loaded sheet.
class _SheetContent extends ConsumerWidget {
  const _SheetContent({required this.sheet});

  final ClassResultSheet sheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examinationId = ref.watch(
      resultFilterProvider.select((filter) => filter.examinationId),
    );
    final classId = ref.watch(
      resultFilterProvider.select((filter) => filter.classId),
    );
    final isEditing = ref.watch(
      resultEditProvider.select((state) => state.isEditing),
    );
    //
    final isPublished = ref.watch(
      publishStatusProvider.select((s) => s.value?.isPublished ?? false),
    );
    //
    final notifier = ref.read(resultEditProvider.notifier);

    if (examinationId == null || classId == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Toolbar ---
        ResultSheetToolbar(sheet: sheet, examinationId: examinationId),
        const SizedBox(height: AppSpacing.sm),

        // --- Table ---
        ResultSheetTable(
          sheet: sheet,
          isEditing: isEditing,
          onCellChanged: notifier.setValue,
        ),
        const SizedBox(height: AppSpacing.md),

        // --- Publish ---
        // --- Publish ---
        ResultPublishBar(
          sheet: sheet,
          isEditing: isEditing,
          isPublished: isPublished,
          onPublish: () => _publish(
            context,
            ref,
            examinationId: examinationId,
            classId: classId,
          ),
        ),
      ],
    );
  }

  /// Publishes the class result, then refreshes the status provider.
  ///
  /// Errors (for example an RLS denial for non-admins) are shown instead of
  /// being swallowed, so a failed publish is never reported as success.
  Future<void> _publish(
      BuildContext context,
      WidgetRef ref, {
        required String examinationId,
        required int classId,
      }) async {
    try {
      await ref.read(resultRepositoryProvider).publishResult(
        classId: classId,
        examinationId: examinationId,
      );
      ref.invalidate(publishStatusProvider);

      if (!context.mounted) return;
      AppSnackbar.show(context, 'Result published successfully.');
    } catch (error) {
      if (!context.mounted) return;
      AppSnackbar.show(context, error.toString(), isError: true);
    }
  }
}



class _Hint extends StatelessWidget {
  const _Hint(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Text(
        message,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
      ),
    );
  }
}
