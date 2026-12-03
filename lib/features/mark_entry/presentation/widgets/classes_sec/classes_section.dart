
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/constant/app_colors.dart'; // আপনার AppColors ফাইলের আসল path অনুযায়ী মিলিয়ে নিন
import '../../../../teacher/dashboard/provider/teacher_class_provider.dart';
import '../../../../teacher/dashboard/widgets/quick_actions/class_card.dart';
import '../../../../teacher/dashboard/widgets/quick_actions/column_header.dart';

/// Dashboard-এর "Classes & Subjects" অংশ।
///
/// শিক্ষকের যোগ করা ক্লাসগুলো [ClassCard] আকারে দেখায় এবং নিচে
/// "Add Class" ও "Delete Class" বাটন রাখে। Delete শুধু নির্বাচিত ক্লাসের জন্য সক্রিয় হয়।
class ClassesSection extends ConsumerWidget {
  final AsyncValue<List<TeacherClass>> classesAsync;
  final ClassCatalog? catalog;
  final bool busy;
  final int? selectedClassId;
  final int? selectedSubjectId;
  final Function(TeacherClass) onSelectClass;
  final Function(TeacherClass, TeacherSubject) onSelectSubject;
  final Function(TeacherClass, int) onAddSubject;
  final Function(TeacherSubject) onRemoveSubject;
  final Function(TeacherClass) onDeleteClass;
  final VoidCallback onAddClassPressed;

  const ClassesSection({
    super.key,
    required this.classesAsync,
    required this.catalog,
    required this.busy,
    required this.selectedClassId,
    required this.selectedSubjectId,
    required this.onSelectClass,
    required this.onSelectSubject,
    required this.onAddSubject,
    required this.onRemoveSubject,
    required this.onDeleteClass,
    required this.onAddClassPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teacherClasses = classesAsync.value ?? const <TeacherClass>[];

    // বর্তমানে সিলেক্ট করা ক্লাস (Delete Class বাটনের জন্য)
    TeacherClass? selectedClass;
    for (final c in teacherClasses) {
      if (c.id == selectedClassId) selectedClass = c;
    }

    final isAddEnabled = !busy && catalog != null;
    final isDeleteEnabled = !busy && selectedClass != null;

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 10);
    const buttonMinSize = Size.fromHeight(44);
    const buttonTextStyle = TextStyle(fontSize: 13, fontWeight: FontWeight.w600);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ColumnHeader(title: 'Classes & Subjects'),
        const SizedBox(height: 12),

        classesAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ),
          error: (error, _) => Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.error.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppColors.error,
                  size: 28,
                ),
                const SizedBox(height: 8),
                Text(
                  'ডাটা লোড করতে সমস্যা হয়েছে!\n$error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                  ),
                  onPressed: () => ref.invalidate(teacherClassesProvider),
                  child: const Text('আবার চেষ্টা করুন'),
                ),
              ],
            ),
          ),
          data: (list) {
            if (list.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Text(
                  'কোনো ক্লাস যোগ করা হয়নি। নিচের Add Class চাপুন।',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              );
            }

            return Column(
              children: list.map((teacherClass) {
                final chosenIds = teacherClass.subjects
                    .map((s) => s.classSubjectId)
                    .toSet();
                final availableSubjects = (catalog?.subjects ?? const [])
                    .where((s) =>
                s.classId == teacherClass.classId &&
                    !chosenIds.contains(s.classSubjectId))
                    .toList();

                return ClassCard(
                  teacherClass: teacherClass,
                  isSelected: selectedClassId == teacherClass.id,
                  selectedSubjectId: selectedSubjectId,
                  availableSubjects: availableSubjects,
                  busy: busy,
                  onSelectClass: () => onSelectClass(teacherClass),
                  onSelectSubject: (subject) {
                    onSelectSubject(teacherClass, subject);
                  },
                  onAddSubject: (classSubjectId) =>
                      onAddSubject(teacherClass, classSubjectId),
                  onRemoveSubject: onRemoveSubject,
                );
              }).toList(),
            );
          },
        ),

        const SizedBox(height: 12),

        // নিচের দুই বাটন: Add Class (সক্রিয়: Indigo) ও Delete Class (সক্রিয়: লাল)
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: buttonMinSize,
                  padding: buttonPadding,
                  shape: buttonShape,
                  textStyle: buttonTextStyle,
                  foregroundColor: AppColors.primary,
                  backgroundColor:
                  isAddEnabled ? AppColors.primaryLight : null,
                  disabledForegroundColor: AppColors.textMuted,
                  side: BorderSide(
                    color: isAddEnabled
                        ? AppColors.primarySoft
                        : AppColors.border,
                  ),
                ),
                onPressed: isAddEnabled ? onAddClassPressed : null,
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'Add Class',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: buttonMinSize,
                  padding: buttonPadding,
                  shape: buttonShape,
                  textStyle: buttonTextStyle,
                  foregroundColor: AppColors.error,
                  disabledForegroundColor: AppColors.textMuted,
                  side: BorderSide(
                    color: isDeleteEnabled
                        ? AppColors.error.withValues(alpha: 0.5)
                        : AppColors.border,
                  ),
                ),
                onPressed: isDeleteEnabled
                    ? () => onDeleteClass(selectedClass!)
                    : null,
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text(
                  'Delete Class',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
