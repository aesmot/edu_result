import 'package:material_ui/material_ui.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../examination/domain/models/examination_model.dart';
import '../../../examination/widgets/examination_dropdown.dart';
import '../../../result_view/presentation/screens/teacher_result_screen.dart';
import '../../navigation/teacher_bottom_navigation.dart';
import '../widgets/dashboard_quick_actions.dart';
import 'profile_screen.dart';

/// শিক্ষকের মূল ড্যাশবোর্ড।
///
/// নিচের নেভিগেশন বারে তিনটি ট্যাব:
/// 0 = Home, 1 = Result, 2 = Profile
///
/// AppBar শুধু এই স্ক্রিনে থাকে, ট্যাবের ভেতরের স্ক্রিনে আলাদা AppBar দেখানো হয় না।
class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() =>
      _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  /// ড্যাশবোর্ডে বর্তমানে নির্বাচিত পরীক্ষা।
  ExaminationModel? selectedExam;

  /// বর্তমানে সক্রিয় ট্যাব।
  int _currentIndex = 0;

  /// Home ট্যাবের কনটেন্ট।
  Widget _buildHome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // পেজ টাইটেল ও নির্দেশনা (একসাথে একটি গ্রুপ)
          const Text(
            'Dashboard',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Select an exam, then pick a class and subject',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 16),

          ExaminationDropdown(
            selectedExaminationId: selectedExam?.id,
            onChanged: (examination) {
              setState(() {
                selectedExam = examination;
              });
            },
          ),

          const SizedBox(height: 16),

          DashboardQuickActions(selectedExam: selectedExam),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: const UserAppBar(),

      // IndexedStack: ট্যাব বদলালেও আগের ট্যাবের অবস্থা ধরে রাখে
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHome(),
          // Dashboard-এর AppBar-ই ব্যবহার হবে, তাই এখানে লুকানো
          const TeacherResultScreen(showAppBar: false),
          const ProfileScreen(),
        ],
      ),

      bottomNavigationBar: TeacherBottomNavigation(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
