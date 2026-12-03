
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constant/app_colors.dart';
import '../../result_view/presentation/screens/admin_result_screen.dart';
import '../../subject/screens/admin_classwise_subject_list.dart';
import '../presentation/providers/admin_dashboard_statecard_provider.dart';

class AdminDashboardStatusCard extends ConsumerStatefulWidget {
  const AdminDashboardStatusCard({super.key});

  @override
  ConsumerState<AdminDashboardStatusCard> createState() =>
      _AdminDashboardStatusCardState();
}

class _AdminDashboardStatusCardState
    extends ConsumerState<AdminDashboardStatusCard> {
  int selectedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(adminDashboardStatecardProvider);

    return statsAsync.when(
      loading: () => const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => SizedBox(
        height: 80,
        child: Center(
          child: Text('ডাটা লোড করতে সমস্যা হয়েছে: $err'),
        ),
      ),
      data: (stats) {
        final dashboardItems = [
          {
            'title': 'Total Students',
            'count': stats.totalStudents.toString(),
            'icon': Icons.people_rounded,
            'accentColor': AppColors.primary,
          },
          {
            'title': 'Subject',
            'count': stats.totalSubjects.toString(),
            'icon': Icons.co_present_rounded,
            'accentColor': AppColors.success,
          },
          {
            'title': 'View Result',
            'count': stats.totalResults.toString(),
            'icon': Icons.school_rounded,
            'accentColor': AppColors.heroGradientEnd,
          },
          {
            'title': 'Examinations',
            'count': stats.totalExaminations.toString(),
            'icon': Icons.assignment_rounded,
            'accentColor': AppColors.warning,
          },
        ];

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth >= 750;
                  final crossAxisCount = isDesktop ? 4 : 2;

                  return GridView.builder(
                    itemCount: dashboardItems.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      mainAxisExtent: isDesktop ? 86 : 82,
                    ),
                    itemBuilder: (context, index) {
                      final item = dashboardItems[index];
                      final isActive = selectedIndex == index;
                      final accentColor =
                      item['accentColor'] as Color;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                          });

                          if (item['title'] == 'Subject') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                const AdminClasswiseSubjectList(),
                              ),
                            );
                          } else if (item['title'] == 'View Result') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                const AdminResultScreen(),
                              ),
                            );
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isActive
                                  ? accentColor
                                  : AppColors.border,
                              width: isActive ? 1.5 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withValues(
                                  alpha: isActive ? 0.12 : 0.04,
                                ),
                                blurRadius: isActive ? 8 : 3,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 4,
                                  color: accentColor,
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 42,
                                          height: 42,
                                          decoration: BoxDecoration(
                                            color: accentColor.withValues(
                                              alpha: 0.10,
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(10),
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            item['icon'] as IconData,
                                            size: 28,
                                            color: accentColor,
                                          ),
                                        ),
                                        const SizedBox(width: 9),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                            MainAxisAlignment.center,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                item['title'] as String,
                                                maxLines: 1,
                                                overflow:
                                                TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                  AppColors.textSecondary,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                item['count'] as String,
                                                maxLines: 1,
                                                style: const TextStyle(
                                                  fontSize: 19,
                                                  fontWeight: FontWeight.w800,
                                                  color:
                                                  AppColors.textPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
