
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/widgets/bottom_nav_bar.dart';
import '../../../features/admin/screens/admin_screen.dart';
import 'management_menu_card.dart';




class ManagementScreen extends StatelessWidget {
  const ManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Management'),
        centerTitle: false,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Institution Management',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Manage students, teachers and academic resources.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),

              ManagementMenuCard(
                title: 'Students',
                subtitle: 'Add, edit and manage students',
                icon: Icons.people_alt_outlined,
                onTap: () {},
              ),
              const SizedBox(height: 12),

              ManagementMenuCard(
                title: 'Teachers',
                subtitle: 'Manage teachers and approvals',
                icon: Icons.person_outline,
                onTap: () {},
              ),
              const SizedBox(height: 12),

              ManagementMenuCard(
                title: 'Subjects',
                subtitle: 'Manage subjects and assignments',
                icon: Icons.menu_book_outlined,
                onTap: () {},
              ),
              const SizedBox(height: 12),

              ManagementMenuCard(
                title: 'Classes',
                subtitle: 'Manage class information',
                icon: Icons.school_outlined,
                onTap: () {},
              ),
              const SizedBox(height: 12),

              ManagementMenuCard(
                title: 'Examinations',
                subtitle: 'Create and manage examinations',
                icon: Icons.event_note_outlined,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: BottomNavBar(
        currentIndex: 2,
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
            // Results navigation later.
              break;

            case 2:
            // Already on Management.
              break;

            case 3:
            // Profile navigation later.
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assessment_outlined),
            label: 'Results',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Manage',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
