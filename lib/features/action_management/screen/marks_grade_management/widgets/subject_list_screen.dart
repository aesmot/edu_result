import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/features/action_management/screen/marks_grade_management/widgets/subject_item_card.dart';
import 'package:result_management_system/shared/widgets/app_bar.dart';

import '../../../../subject/domain/models/class_subjects.dart';
import '../../../../subject/providers/admin_subject_provider.dart';

class SubjectListScreen extends ConsumerWidget {
  const SubjectListScreen({
    super.key,
    required this.classNum, // এখন এটা classId
    required this.className, // এই লাইনটি যোগ করা হলো
  });

  final int classNum;
  final String className; // এই লাইনটি যোগ করা হলো

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classesAsync = ref.watch(adminClassSubjectsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: UserAppBar(),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: classesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'ত্রুটি: $e',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: () =>
                            ref.invalidate(adminClassSubjectsProvider),
                        child: const Text('আবার চেষ্টা করুন'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (groups) {
                ClassSubjects? group;
                for (final g in groups) {
                  if (g.classId == classNum) group = g;
                }

                if (group == null || group.subjects.isEmpty) {
                  return const Center(
                    child: Text(
                      'এই ক্লাসে কোনো subject নেই',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                final subjects = group.subjects;

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: subjects.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SubjectItemCard(
                        subject: subjects[index],
                        classNum: classNum,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
