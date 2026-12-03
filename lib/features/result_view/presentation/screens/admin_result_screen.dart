
import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/shared/widgets/app_bar.dart';
import 'package:result_management_system/shared/widgets/bottom_nav_bar.dart';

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

    );
  }
}
