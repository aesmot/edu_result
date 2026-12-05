
import 'package:material_ui/material_ui.dart';

import 'package:result_management_system/features/admin/screens/admin_screen_status_card.dart';
import 'package:result_management_system/features/admin/screens/recent_acitivity_list.dart';
import 'package:result_management_system/features/admin/screens/widget/admin_quick_action_list.dart';
import 'package:result_management_system/features/admin/screens/widget/exam_analytics/exam_analytics_section.dart';
import 'package:result_management_system/features/admin/screens/widget/examination_overview/examination_overview_card.dart';
import 'package:result_management_system/shared/widgets/section_heading.dart';

import '../../../core/constant/app_colors.dart';
import '../../../core/constant/app_spacing.dart';
import '../../../shared/widgets/app_bar.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';
import '../../../shared/widgets/nav_bar/management_screen.dart';
import '../../result_view/presentation/screens/admin_result_screen.dart';

/// Main dashboard screen for administrative operations.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const UserAppBar(),
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.contentMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dashboard overview and institutional statistics.
                  const SizedBox(height: AppSpacing.md),

                  const SectionHeading(
                    title: 'Admin Dashboard',
                    icon: Icons.grid_view_rounded,
                  ),

                  const SizedBox(height: AppSpacing.md),

                  const AdminDashboardStatusCard(),

                  const SizedBox(height: AppSpacing.lg),

                  // Current examination and marks entry progress.
                  const SectionHeading(
                    title: 'Examination Overview',
                    icon: Icons.event_note_rounded,
                  ),

                  const SizedBox(height: AppSpacing.md),

                  const ExaminationOverviewCard(
                    examinationName: 'Annual Examination',
                    academicYear: '2026',
                    isActive: true,
                    completedClasses: 6,
                    totalClasses: 10,
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Shortcuts to administrative management features.
                  const SectionHeading(
                    title: 'Action Management',
                    icon: Icons.grid_view_rounded,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const AdminQuickActionsSection(),
                  const SizedBox(height: AppSpacing.lg),

                  //Shortcuts to administrative management features.


                  ExamAnalyticsSection(),
                  const SizedBox(height: AppSpacing.lg),

                  // Recent administrative activities and updates.
                  const SectionHeading(
                    title: 'Recent Activities',
                    icon: Icons.history_rounded,
                  ),

                  const SizedBox(height: AppSpacing.md),

                  const RecentActivitiesList(),

                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ),
        ),
      ),

      // Admin bottom navigation.


      bottomNavigationBar: BottomNavBar(
        currentIndex: 0,
        onTap: (index) {
          switch (index) {
            case 0:
            // Already on Admin Dashboard.
              break;
            case 1:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminResultScreen(),
                ),
              );
              break;

            case 2:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const ManagementScreen(),
                ),
              );
              break;

            case 3:
            // Profile navigation will be connected next.
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assessment_rounded),
            label: 'Results',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.manage_accounts_rounded),
            label: 'Management',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
