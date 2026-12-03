
import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/features/teacher/dashboard/widgets/quick_actions/subject_chip.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../provider/teacher_class_provider.dart';
import 'add_subject_dropdown.dart';

/// একটি ক্লাসের কার্ড: একই সারিতে ক্লাসের নাম, বিষয়ের chip ও "+ Subject" বাটন।
///
/// chip বেশি হলে শুধু chip-এর অংশ নতুন লাইনে নামে।
/// নির্বাচিত ক্লাসে হালকা Indigo ব্যাকগ্রাউন্ড ও Indigo border দেখায়।
class ClassCard extends StatelessWidget {
  const ClassCard({
    super.key,
    required this.teacherClass,
    required this.isSelected,
    required this.selectedSubjectId,
    required this.availableSubjects,
    required this.busy,
    required this.onSelectSubject,
    required this.onAddSubject,
    required this.onRemoveSubject,
    required this.onSelectClass,
  });

  final TeacherClass teacherClass;
  final bool isSelected;
  final int? selectedSubjectId;
  final List<SubjectOption> availableSubjects;
  final bool busy;
  final void Function(TeacherSubject subject) onSelectSubject;
  final void Function(int classSubjectId) onAddSubject;
  final void Function(TeacherSubject subject) onRemoveSubject;
  final VoidCallback onSelectClass;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSelectClass,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // বাঁ: ক্লাসের নাম (chip-এর প্রথম লাইনের সাথে মেলানো)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 88),
              child: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  teacherClass.className,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // মাঝে: বিষয়ের chip (জায়গা কম পড়লে নিচের লাইনে নামে)
            Expanded(
              child: teacherClass.subjects.isEmpty
                  ? const SizedBox.shrink()
                  : Wrap(
                spacing: 8,
                runSpacing: 8,
                children: teacherClass.subjects.map((subject) {
                  final isSubjectSelected =
                      isSelected && selectedSubjectId == subject.id;
                  return SubjectChip(
                    label: subject.name,
                    selected: isSubjectSelected,
                    onTap: () => onSelectSubject(subject),
                    onRemove:
                    busy ? null : () => onRemoveSubject(subject),
                  );
                }).toList(),
              ),
            ),

            // ডান: "+ Subject" বাটন
            if (availableSubjects.isNotEmpty) ...[
              const SizedBox(width: 8),
              AddSubjectDropdown(
                options: availableSubjects,
                enabled: !busy,
                onSelected: onAddSubject,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
