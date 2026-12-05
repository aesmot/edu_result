
import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/shared/widgets/app_bar.dart';
import 'package:result_management_system/shared/widgets/bottom_nav_bar.dart';
import 'package:result_management_system/features/admin/screens/admin_screen.dart';

import '../../../../shared/widgets/nav_bar/management_screen.dart';
import '../../../../shared/widgets/section_heading.dart';
import '../widgets/admin_result_view_widget/class_result_list.dart';
import '../widgets/admin_result_view_widget/admin_result_exam_selector.dart';
import '../widgets/result_action_buttons.dart';

class AdminResultScreen extends StatelessWidget {
  const AdminResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const UserAppBar(),

      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: const SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeading(
                    title: 'Select Examination',
                    icon: Icons.menu_book_rounded,
                  ),
                  SizedBox(height: 14),
                  AdminResultExamSelector(),
                  SizedBox(height: 26),

                  SectionHeading(
                    title: 'CLASS-WISE RESULT OVERVIEW',
                    icon: Icons.menu_book_rounded,
                  ),
                  SizedBox(height: 14),
                  ClassResultList(),
                  SizedBox(height: 26),

                  SectionHeading(
                    title: 'PRINT YOUR RESULT',
                    icon: Icons.print_rounded,
                  ),
                  SizedBox(height: 14),
                  ResultActionButtons(),
                  SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),

      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminScreen(),
                ),
              );
              break;

            case 1:
            // Already on Results screen.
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
            // Profile navigation will be connected later.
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
