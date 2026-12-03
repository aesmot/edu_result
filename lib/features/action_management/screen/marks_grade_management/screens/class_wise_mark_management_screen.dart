
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/widgets/app_bar.dart';
import '../widgets/class_list_screen.dart';
import '../widgets/mark_grade_action_buttons.dart';

class ClassWiseMarkManagementScreen extends StatefulWidget {
  const ClassWiseMarkManagementScreen({super.key});

  @override
  State<ClassWiseMarkManagementScreen> createState() =>
      _ClassWiseMarkManagementScreenState();
}

class _ClassWiseMarkManagementScreenState
    extends State<ClassWiseMarkManagementScreen> {
 // final String _selectedMode = 'mark';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //backgroundColor: const Color(0xFFF5F7FB),
      appBar: UserAppBar(),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Class-wise Mark Management',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 12),
                  MarkGradeActionButtons(
                  ),
                  const SizedBox(height: 20),
                  ClassListScreen(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
