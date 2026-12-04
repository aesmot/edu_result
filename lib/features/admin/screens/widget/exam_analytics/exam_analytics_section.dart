import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/features/admin/screens/widget/exam_analytics/subject_performance.dart';

import 'exam_analytics_card.dart';
import 'exam_analytics_summary.dart';
import 'class_wise_performance.dart';

/// Combines examination analytics widgets into one section.
class ExamAnalyticsSection extends StatefulWidget {
  const ExamAnalyticsSection({super.key});

  @override
  State<ExamAnalyticsSection> createState() => _ExamAnalyticsSectionState();
}

class _ExamAnalyticsSectionState extends State<ExamAnalyticsSection> {
  final List<String> _examOptions = const [
    'Annual Exam 2026',
    'Half-Yearly 2026',
    'Test Exam 2026',
  ];

  String _selectedExam = 'Annual Exam 2026';

  @override
  Widget build(BuildContext context) {
    return ExamAnalyticsCard(
      title: 'Exam Analytics',
      subtitle: 'Annual Examination 2026',
      examOptions: _examOptions,
      selectedExam: _selectedExam,
      onExamChanged: (value) {
        if (value == null) return;
        setState(() {
          _selectedExam = value;
        });
      },
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExamAnalyticsSummary(
            totalStudents: 482,
            passedStudents: 444,
            failedStudents: 38,
          ),
          SizedBox(height: 16),
          ClassWisePerformance(
            classes: [
              ClassPerformanceData(
                className: 'Class 1',
                totalStudents: 40,
                passedStudents: 39,
              ),
              ClassPerformanceData(
                className: 'Class 2',
                totalStudents: 42,
                passedStudents: 40,
              ),
              ClassPerformanceData(
                className: 'Class 3',
                totalStudents: 45,
                passedStudents: 42,
              ),
              ClassPerformanceData(
                className: 'Class 4',
                totalStudents: 48,
                passedStudents: 44,
              ),
              ClassPerformanceData(
                className: 'Class 5',
                totalStudents: 50,
                passedStudents: 47,
              ),
              ClassPerformanceData(
                className: 'Class 6',
                totalStudents: 52,
                passedStudents: 48,
              ),
              ClassPerformanceData(
                className: 'Class 7',
                totalStudents: 51,
                passedStudents: 47,
              ),
              ClassPerformanceData(
                className: 'Class 8',
                totalStudents: 50,
                passedStudents: 45,
              ),
              ClassPerformanceData(
                className: 'Class 9',
                totalStudents: 54,
                passedStudents: 46,
              ),
              ClassPerformanceData(
                className: 'Class 10',
                totalStudents: 50,
                passedStudents: 46,
              ),
            ],
          ),
          SizedBox(height: 16),
          SubjectPerformance(
            subjects: [
              SubjectPerformanceData(
                subjectName: 'কুরআন মাজিদ ও তাজভিদ',
                percentage: 96,
              ),
              SubjectPerformanceData(
                subjectName: 'হাদিস শরিফ',
                percentage: 93,
              ),
              SubjectPerformanceData(
                subjectName: 'আরবি ১ম পত্র',
                percentage: 90,
              ),
              SubjectPerformanceData(
                subjectName: 'গণিত',
                percentage: 88,
              ),
              SubjectPerformanceData(
                subjectName: 'বাংলা ১ম পত্র',
                percentage: 85,
              ),
            ],
          ),
        ],
      ),
    );
  }
}