import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';
import 'package:result_management_system/shared/widgets/app_bar.dart';

import '../../../../shared/widgets/section_heading.dart';
import '../../../institution/presentation/widgets/institution_form_dialog.dart';
import '../../../institution/providers/institution_providers.dart';
import '../providers/admin_result_providers.dart';
import 'class_result_table.dart';
import 'result_export/class_result_actions.dart';

/// Student-wise published result of one class for the selected examination.
class ClassResultDetailsScreen extends ConsumerWidget {
  const ClassResultDetailsScreen({
    super.key,
    required this.classId,
    required this.className,
  });

  final int classId;
  final String className;

  /// Longest we wait for the saved institution details before showing an error.
  static const Duration _fetchTimeout = Duration(seconds: 10);

  /// Opens the institution form, pre-filled with the saved details if any.
  Future<void> _editInstitution(BuildContext context, WidgetRef ref) async {
    // Captured before the await so an error is always shown, even if the
    // widget rebuilds while the request is running.
    final messenger = ScaffoldMessenger.of(context);

    try {
      final current = await ref
          .read(institutionProvider.future)
          .timeout(_fetchTimeout);
      debugPrint('[institution] fetched: ${current?.name}');
      if (!context.mounted) return;
      await InstitutionFormDialog.show(context, initial: current);
    } catch (error) {
      debugPrint('[institution] error: $error');
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text('প্রতিষ্ঠানের তথ্য আনা যায়নি: $error')),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(classResultDetailProvider(classId));

    return Scaffold(
      appBar: UserAppBar(),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            // The table is wider than the shared content limit (it grows with
            // the subject count), so this screen uses the full window width.
            constraints: const BoxConstraints(maxWidth: double.infinity),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Heading + export actions ---
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final heading = SectionHeading(
                        title: '$className STUDENT RESULTS',
                        icon: Icons.menu_book_rounded,
                      );

                      // Print / Save PDF are wired in a later step.
                      final actions = ClassResultActions(
                        onPrint: null,
                        onSavePdf: null,
                        onEditInstitution: () => _editInstitution(context, ref),
                      );

                      // Narrow screens: actions drop below the heading.
                      if (constraints.maxWidth < AppBreakpoints.compact) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            heading,
                            const SizedBox(height: AppSpacing.sm),
                            actions,
                          ],
                        );
                      }
                      return Row(
                        children: [Expanded(child: heading), actions],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // --- Result table (loading / error / empty / data) ---
                  detailAsync.when(
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (error, stackTrace) => Text(
                      'ত্রুটি: $error',
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.error),
                    ),
                    data: (detail) => detail.rows.isEmpty
                        ? Text(
                      'No students found in this class.',
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.textMuted),
                    )
                        : ClassResultTable(
                      subjects: detail.subjects,
                      rows: detail.rows,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}