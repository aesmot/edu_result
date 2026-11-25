
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/shared/widgets/app_bar.dart';

import '../../../../subject/providers/admin_subject_provider.dart';
import '../../screens/class_result_summary_card.dart';
import '../teacher_result_list_table.dart';

/// Supabase থেকে সব ক্লাস এনে Class 10 থেকে Class 1 ক্রমে card দেখায়।
class ClassResultList extends ConsumerWidget {
  const ClassResultList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classesAsync = ref.watch(adminClassSubjectsProvider);

    return classesAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (e, _) => Column(
        children: [
          Text('ত্রুটি: $e', style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => ref.invalidate(adminClassSubjectsProvider),
            child: const Text('আবার চেষ্টা করুন'),
          ),
        ],
      ),
      data: (groups) {
        if (groups.isEmpty) {
          return const Text(
            'কোনো ক্লাস পাওয়া যায়নি',
            style: TextStyle(color: Colors.grey),
          );
        }

        // বড় ক্লাস আগে (Class 10 → Class 1)
        final sorted = [...groups]
          ..sort((a, b) => b.classId.compareTo(a.classId));

        return Column(
          children: [
            for (final g in sorted) ...[
              ClassResultSummaryCard(
                className: g.className,
                // TODO: পরের ধাপে আসল হিসাব
                totalStudents: 0,
                passed: 0,
                failed: 0,
                passRate: 0,
                status: 'Pending',
                onViewResults: () => _openResults(context),
              ),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }

  void _openResults(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: UserAppBar(),
          body: const SafeArea(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: ResultListTable(),
            ),
          ),
        ),
      ),
    );
  }
}