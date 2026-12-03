

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/features/teacher/dashboard/widgets/quick_actions/controller/dashboard_actions.dart';

import '../../../examination/domain/models/examination_model.dart';
import '../../../mark_entry/presentation/widgets/classes_sec/classes_section.dart';
import '../../../result_view/presentation/providers/selected_class_subject_provider.dart';
import '../../../result_view/presentation/widgets/manage_results_section.dart';
import '../provider/teacher_class_provider.dart';

/// Dashboard-এর মূল কাজের অংশ (শুধু UI লেআউট)।
///
/// দুই কলাম:
/// - বাঁদিকে [ClassesSection]: ক্লাস ও বিষয় নির্বাচন/ব্যবস্থাপনা
/// - ডানদিকে [ManageResultsSection]: মার্কস এন্ট্রি ও রেজাল্ট দেখা
///
/// সব action logic [DashboardActions]-এ, dialog আলাদা ফাইলে।
class DashboardQuickActions extends ConsumerWidget {
  /// ড্যাশবোর্ডে বর্তমানে নির্বাচিত পরীক্ষা (null হলে কোনোটি বাছা হয়নি)।
  final ExaminationModel? selectedExam;

  const DashboardQuickActions({
    super.key,
    required this.selectedExam,
  });

  /// ক্যাটালগের যেসব ক্লাস শিক্ষক এখনো যোগ করেননি, সেগুলোর তালিকা।
  List<ClassOption> _availableClasses(
      List<TeacherClass> teacherClasses,
      dynamic catalog,
      ) {
    if (catalog == null) return const <ClassOption>[];
    final addedClassIds = teacherClasses.map((c) => c.classId).toSet();
    return (catalog.classes as List<ClassOption>)
        .where((c) => !addedClassIds.contains(c.id))
        .toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = DashboardActions(context, ref);

    final classesAsync = ref.watch(teacherClassesProvider);
    final catalog = ref.watch(classCatalogProvider).value;
    final busy = ref.watch(teacherClassControllerProvider).isLoading;

    final selectedClassId = ref.watch(selectedClassIdProvider);
    final selectedSubjectId = ref.watch(selectedSubjectIdProvider);

    final teacherClasses = classesAsync.value ?? const <TeacherClass>[];

    // নির্বাচিত ID থেকে আসল ক্লাস ও বিষয় অবজেক্ট খুঁজে বের করা।
    TeacherClass? selectedClass;
    TeacherSubject? selectedSubject;

    for (final c in teacherClasses) {
      if (c.id == selectedClassId) {
        selectedClass = c;
        for (final s in c.subjects) {
          if (s.id == selectedSubjectId) selectedSubject = s;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ক্লাস ও বিষয়
        ClassesSection(
          classesAsync: classesAsync,
          catalog: catalog,
          busy: busy,
          selectedClassId: selectedClassId,
          selectedSubjectId: selectedSubjectId,
          onSelectClass: actions.selectClass,
          onSelectSubject: actions.selectSubject,
          onAddSubject: actions.addSubject,
          onRemoveSubject: actions.removeSubject,
          onDeleteClass: actions.deleteClass,
          onAddClassPressed: () => actions.addClass(
            _availableClasses(teacherClasses, catalog),
          ),
        ),

        const SizedBox(height: 16),

        // মার্কস এন্ট্রি ও রেজাল্ট (নিচে সারাংশ কার্ড)
        ManageResultsSection(
          selectedClassName: selectedClass?.className,
          selectedSubjectName: selectedSubject?.name,
          onEnterMarks: () => actions.openMarkEntry(
            selectedExam,
            selectedClass,
            selectedSubject,
          ),
          onViewResults: () => actions.openResults(
            selectedExam,
            selectedClass,
            selectedSubject,
          ),
        ),
      ],
    );
  }
}
