
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';
import 'package:result_management_system/shared/widgets/app_bar.dart';

import '../../../../subject/providers/admin_subject_provider.dart';
import '../../providers/admin_result_providers.dart';
import '../../screens/class_result_summary_card.dart';
import '../class_result_details_screen.dart';
import '../teacher_result_list_table.dart';

/// Shows every class (Class 10 → Class 1) with its real result statistics
/// for the examination selected above.
class ClassResultList extends ConsumerWidget {
  const ClassResultList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examinationId = ref.watch(adminResultExamIdProvider);
    final classesAsync = ref.watch(adminClassSubjectsProvider);

    if (examinationId == null) {
      return Text(
        'Select an examination to see class results.',
        style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
      );
    }

    return classesAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (e, _) => Column(
        children: [
          Text(
            'ত্রুটি: $e',
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton(
            onPressed: () => ref.invalidate(adminClassSubjectsProvider),
            child: const Text('আবার চেষ্টা করুন'),
          ),
        ],
      ),
      data: (groups) {
        if (groups.isEmpty) {
          return Text(
            'কোনো ক্লাস পাওয়া যায়নি',
            style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
          );
        }

        // বড় ক্লাস আগে (Class 10 → Class 1)
        final sorted = [...groups]
          ..sort((a, b) => b.classId.compareTo(a.classId));

        return Column(
          children: [
            for (final g in sorted) ...[
              _ClassResultCard(
                classId: g.classId,
                className: g.className,
                onViewResults: () => _openResults(context, g.classId, g.className),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        );
      },
    );
  }


  void _openResults(BuildContext context, int classId, String className) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ClassResultDetailsScreen(
          classId: classId,
          className: className,
        ),
      ),
    );
  }
}

/// One class card; watches only its own class so cards load independently.
class _ClassResultCard extends ConsumerWidget {
  const _ClassResultCard({
    required this.classId,
    required this.className,
    required this.onViewResults,
  });

  final int classId;
  final String className;
  final VoidCallback onViewResults;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(classResultOverviewProvider(classId));

    return overviewAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Text(
        '$className: $e',
        style: AppTypography.bodySmall.copyWith(color: AppColors.error),
      ),
      data: (overview) {
        final summary = overview.summary;
        final statusName = overview.status.name;

        return ClassResultSummaryCard(
          className: className,
          totalStudents: summary?.totalStudents ?? 0,
          passed: summary?.passed ?? 0,
          failed: summary?.failed ?? 0,
          passRate: summary?.passRate ?? 0,
          status: '${statusName[0].toUpperCase()}${statusName.substring(1)}',
          onViewResults: onViewResults,
        );
      },
    );
  }
}