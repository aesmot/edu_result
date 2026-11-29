import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';
import 'package:result_management_system/features/action_management/screen/result_approval&mark_entry/widget/mark_entry_table/result_sheet_table.dart';
import 'package:result_management_system/shared/widgets/app_bar.dart';
import 'widget/result_sheet_section.dart';

import 'providers/result_filter_provider.dart';
import 'providers/result_provider.dart';
import 'widget/result_approve_card.dart';
import 'widget/result_card.dart';
import 'widget/result_class_dropdown.dart';
import 'widget/result_exam_dropdown.dart';

/// Admin screen: pick an exam + class and review all subject marks at once.
class ResultApprovalMarkEntryScreen extends ConsumerWidget {
  const ResultApprovalMarkEntryScreen({super.key});

  static const double _statCardAspectRatio = 2.2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(resultFilterProvider);
    final notifier = ref.read(resultFilterProvider.notifier);

    return Scaffold(
      appBar: UserAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.contentMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- Overview ---
                const _SectionTitle('Result Overview'),
                const SizedBox(height: AppSpacing.sm),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: _statCardAspectRatio,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  children: const [
                    ResultStatCard(title: 'Pending', value: '18'),
                    ResultStatCard(title: 'Approved', value: '0'),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // --- Filters ---
                _FilterRow(
                  examinationId: filter.examinationId,
                  classId: filter.classId,
                  onExamChanged: notifier.selectExam,
                  onClassChanged: notifier.selectClass,
                ),
                const SizedBox(height: AppSpacing.lg),

                // --- Class result sheet (live data) ---
                const _SectionTitle('Student Marks'),
                const SizedBox(height: AppSpacing.sm),
                const ResultSheetSection(),
                const SizedBox(height: AppSpacing.lg),

                // --- Approval list (still dummy) ---

                // --- Management actions ---
                const _SectionTitle('Management Actions'),
                const SizedBox(height: AppSpacing.sm),
                ResultActionCard(
                  icon: Icons.bar_chart_rounded,
                  iconBgColor: AppColors.accentLight,
                  iconColor: AppColors.accent,
                  title: 'Result Summary',
                  subtitle: 'View result statistics',
                  onTap: () {
                    // TODO: Navigate to Result Summary Screen.
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Exam + class dropdowns; stacks vertically on narrow screens.
class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.examinationId,
    required this.classId,
    required this.onExamChanged,
    required this.onClassChanged,
  });

  final String? examinationId;
  final int? classId;
  final ValueChanged<String?> onExamChanged;
  final ValueChanged<int?> onClassChanged;

  @override
  Widget build(BuildContext context) {
    final exam = ResultExamDropdown(
      selectedExamId: examinationId,
      onChanged: onExamChanged,
    );
    final cls = ResultClassDropdown(
      selectedClassId: classId,
      onChanged: onClassChanged,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AppBreakpoints.compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [exam, const SizedBox(height: AppSpacing.md), cls],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: exam),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: cls),
          ],
        );
      },
    );
  }
}

/// Handles loading / error / empty / data states of the result table.


class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.h3.copyWith(color: AppColors.textPrimary),
    );
  }
}

