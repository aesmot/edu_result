
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:result_management_system/core/constant/app_colors.dart';

import 'activity_log/presentation/providers/activity_log_providers.dart';
import 'activity_log/widget/activity_item.dart';





class RecentActivitiesList extends ConsumerWidget {
  const RecentActivitiesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activitiesAsync = ref.watch(recentActivitiesProvider);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          activitiesAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stack) => _buildMessage(
              icon: Icons.error_outline_rounded,
              message: 'Unable to load activities',
            ),
            data: (activities) {
              if (activities.isEmpty) {
                return _buildMessage(
                  icon: Icons.inbox_outlined,
                  message: 'No activities yet',
                );
              }

              final recentActivities = activities.take(5).toList();

              return Column(
                children: List.generate(recentActivities.length, (index) {
                  final activity = recentActivities[index];

                  return Column(
                    children: [
                      ActivityItem(
                        //title: _formatAction(activity.actionType.name),
                        actorName: activity.actorName ?? 'Unknown user',
                        description: activity.description,
                        time: _formatTime(activity.createdAt),
                        icon: _getActivityIcon(activity.actionType.name),
                        color: _getActivityColor(activity.actionType.name),
                      ),
                      if (index != recentActivities.length - 1)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          child: Divider(
                            height: 1,
                            color: AppColors.border,
                          ),
                        ),
                    ],
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String message,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 25),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 30, color: AppColors.textMuted),
            const SizedBox(height: 9),
            Text(
              message,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
/*
  String _formatAction(String action) {
    const titles = {
      'teacher_signup': 'New Teacher Signup',
      'teacher_approved': 'Teacher Approved',
      'teacher_status_updated': 'Teacher Status Updated',
      'mark_created': 'Marks Entered',
      'mark_updated': 'Marks Updated',
      'subject_added': 'Subject Added',
      'subject_updated': 'Subject Updated',
      'subject_deleted': 'Subject Deleted',
      'exam_created': 'Examination Created',
      'exam_updated': 'Examination Updated',
      'exam_deleted': 'Examination Deleted',
    };

    return titles[action] ??
        action.replaceAll('_', ' ').split(' ').map((word) {
          if (word.isEmpty) return word;
          return '${word[0].toUpperCase()}${word.substring(1)}';
        }).join(' ');
  }
*/
  IconData _getActivityIcon(String action) {
    if (action.contains('teacher')) return Icons.person_outline_rounded;
    if (action.contains('mark')) return Icons.edit_note_outlined;
    if (action.contains('subject')) return Icons.menu_book_rounded;
    if (action.contains('exam')) return Icons.assignment_outlined;

    return Icons.notifications_none_rounded;
  }

  Color _getActivityColor(String action) {
    if (action.contains('teacher')) return const Color(0xFF8B5CF6);
    if (action.contains('mark')) return const Color(0xFF0D9488);
    if (action.contains('subject')) return const Color(0xFF3B82F6);
    if (action.contains('exam')) return const Color(0xFFF59E0B);

    return AppColors.primaryGradientStart;
  }

  String _formatTime(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);

    if (difference.inSeconds < 60) return 'Just now';
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    }
    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}

