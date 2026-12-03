
import 'package:material_ui/material_ui.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_spacing.dart';

import '../../../action_management/screen/assign_subject_class_manage/assign_subject_class_manage_screen.dart';
import '../../../action_management/screen/marks_grade_management/screens/class_wise_mark_management_screen.dart';
import '../../../action_management/screen/result_approval_mark_entry/result_approval_mark_entry_screen.dart';
import '../../../action_management/widget/teacher_list_screen.dart';

/// Displays quick access actions for administrative operations.
class AdminQuickActionsSection extends StatelessWidget {
  const AdminQuickActionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> actions = [
      {
        'title': 'Master Result Reports & Approval',
        'subtitle': 'Review results and give final approval',
        'icon': Icons.insights_rounded,
        'color': AppColors.error,
        'page': ResultApprovalMarkEntryScreen(),
      },
      {
        'title': 'Student Management',
        'subtitle': 'Add, edit and manage student records',
        'icon': Icons.school_rounded,
        'color': AppColors.primary,
        'page': null,
      },
      {
        'title': 'Manage Teachers',
        'subtitle': 'Add, edit or remove teachers and users',
        'icon': Icons.people_rounded,
        'color': AppColors.success,
        'page': TeacherListScreen(),
      },
      {
        'title': 'Assign Classes & Subjects',
        'subtitle': 'Manage class distribution and subject assignment',
        'icon': Icons.menu_book_rounded,
        'color': AppColors.primary,
        'page': AssignSubjectClassManageScreen(),
      },
      {
        'title': 'Marks & Grade Calculation',
        'subtitle': 'Set up marks, total marks and grading rules',
        'icon': Icons.note_add_rounded,
        'color': AppColors.warning,
        'page': ClassWiseMarkManagementScreen(),
      },
    ];

    return ListView.separated(
      itemCount: actions.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (context, index) =>
      const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final action = actions[index];
        final Color mainColor = action['color'] as Color;
        final Widget? page = action['page'] as Widget?;

        return InkWell(
          onTap: () {
            // Navigate only when a destination screen is available.
            if (page != null) {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => page,
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: AppColors.border,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Action icon with a consistent application color.
                Container(
                  width: AppSpacing.xxl,
                  height: AppSpacing.xxl,
                  decoration: BoxDecoration(
                    color: mainColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    action['icon'] as IconData,
                    color: mainColor,
                    size: AppIconSize.md,
                  ),
                ),

                const SizedBox(width: AppSpacing.md),

                // Action title and supporting description.
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        action['title'] as String,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        action['subtitle'] as String,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Indicates that the action can be opened.
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: AppIconSize.sm,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ),
          ),
        );
      },
    );
  }
}
