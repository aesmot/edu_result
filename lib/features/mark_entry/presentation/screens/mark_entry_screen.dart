import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/shared/widgets/app_snackbar.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../providers/mark_entry_providers.dart';
import '../widgets/mark_entry_table.dart';
import '../widgets/student_mark_row.dart';
import '../widgets/mark_entry_bottom_bar.dart';
import '../widgets/mark_exam_info_card.dart';
import '../widgets/mark_entry_section_header.dart';

/// মার্কস এন্ট্রি স্ক্রিন: নির্বাচিত পরীক্ষা, ক্লাস ও বিষয়ের শিক্ষার্থীদের নম্বর ওঠানো ও প্রকাশ করা।
class MarkEntryScreen extends ConsumerWidget {
  final String examinationId;
  final String examinationName;
  final int? academicYear;
  final String className;
  final String subjectName;
  final int classSubjectId;

  const MarkEntryScreen({
    super.key,
    required this.examinationId,
    required this.examinationName,
    this.academicYear,
    required this.className,
    required this.subjectName,
    required this.classSubjectId,
  });

  int _parseClassId(String className) {
    final match = RegExp(r'\d+').firstMatch(className);
    return match != null ? int.parse(match.group(0)!) : 1;
  }

  MarkEntryArgs get _args => (
  examinationId: examinationId,
  classSubjectId: classSubjectId,
  classId: _parseClassId(className),
  );

  /// সফল হলে সবুজ, ব্যর্থ হলে লাল snackbar (কেন্দ্রীয় [AppSnackbar] ব্যবহার করে)।
  void _showMessage(
      BuildContext context,
      String message, {
        bool isError = false,
      }) {
    AppSnackbar.show(context, message, isError: isError);
  }

  Future<void> _publish(
      BuildContext context,
      WidgetRef ref,
      ) async {
    final result = await ref.read(markEntryProvider(_args).notifier).save();

    if (!context.mounted) return;

    _showMessage(
      context,
      result.message,
      isError: !result.ok,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sheetAsync = ref.watch(markEntryProvider(_args));

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: const UserAppBar(),
      body: sheetAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 40,
                  color: AppColors.error,
                ),
                const SizedBox(height: 12),
                Text(
                  'ডেটা লোড করতে সমস্যা হয়েছে:\n$error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => ref.invalidate(markEntryProvider(_args)),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('আবার চেষ্টা করুন'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        data: (sheet) => _buildBody(context, ref, sheet),
      ),
    );
  }

  Widget _buildBody(
      BuildContext context,
      WidgetRef ref,
      MarkEntryState sheet,
      ) {
    final notifier = ref.read(markEntryProvider(_args).notifier);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MarkExamInfoCard(
                  examName: examinationName,
                  academicYear: academicYear?.toString() ?? 'N/A',
                  className: className,
                  subjectName: subjectName,
                ),

                const SizedBox(height: 16),

                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: notifier.toggleEditing,
                    icon: Icon(
                      sheet.isEditing ? Icons.check : Icons.edit_outlined,
                      size: 18,
                    ),
                    label: Text(
                      sheet.isEditing ? 'Done' : 'Edit Marks',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      backgroundColor: AppColors.primaryLight,
                      side: const BorderSide(color: AppColors.primarySoft),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                MarkEntrySectionHeader(
                  title: 'Student Marks Entry',
                  subtitle: 'Enter marks for each student',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${sheet.students.length} Students',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                MarkEntryTable(
                  showMcq: sheet.showMcq,
                  showTheory: sheet.showTheory,
                  showPractical: sheet.showPractical,
                  children: [
                    for (final student in sheet.students)
                      StudentMarkRow(
                        key: ValueKey(student.roll),
                        roll: student.roll,
                        name: student.name,
                        mcqController: student.mcqController,
                        theoryController: student.theoryController,
                        practicalController: student.practicalController,
                        showMcq: sheet.showMcq,
                        showTheory: sheet.showTheory,
                        showPractical: sheet.showPractical,
                        mcqMax: sheet.mcqMax,
                        theoryMax: sheet.theoryMax,
                        practicalMax: sheet.practicalMax,
                        total: sheet.totalOf(student),
                        onMcqChanged: (_) => notifier.markChanged(),
                        onTheoryChanged: (_) => notifier.markChanged(),
                        onPracticalChanged: (_) => notifier.markChanged(),
                        isEditing: sheet.isEditing,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),

        MarkEntryBottomBar(
          enteredCount: sheet.enteredCount,
          totalStudents: sheet.students.length,
          onPublish: () => _publish(context, ref),
        ),
      ],
    );
  }
}
