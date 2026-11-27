


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/features/action_management/screen/result_approval&mark_entry/widget/mark_entry_table/mark_table.dart';

import 'package:result_management_system/shared/widgets/app_bar.dart';

import 'package:result_management_system/features/action_management/screen/result_approval&mark_entry/widget/result_approve_card.dart';
import 'package:result_management_system/features/action_management/screen/result_approval&mark_entry/widget/result_card.dart';
import 'package:result_management_system/features/action_management/screen/result_approval&mark_entry/widget/result_exam_dropdown.dart';
import 'package:result_management_system/features/action_management/screen/result_approval&mark_entry/widget/result_class_dropdown.dart';

import '../../../mark_entry/presentation/widgets/mark_entry_table.dart';

class ResultApprovalMarkEntryScreen extends ConsumerStatefulWidget {
  const ResultApprovalMarkEntryScreen({super.key});

  @override
  ConsumerState<ResultApprovalMarkEntryScreen> createState() =>
      _ResultApprovalMarkEntryScreenState();
}

class _ResultApprovalMarkEntryScreenState
    extends ConsumerState<ResultApprovalMarkEntryScreen> {
  String? selectedExamId;
  int? selectedClassId;

  // Temporary result data. Replace with actual result data later.
  final List<Map<String, dynamic>> resultData = [
    {
      'sl': 1,
      'studentId': 'STD-1001',
      'roll': '01',
      'totalMark': 850,
      'gpa': '5.00',
      'status': 'Pending',
    },
    {
      'sl': 2,
      'studentId': 'STD-1002',
      'roll': '02',
      'totalMark': 720,
      'gpa': '4.50',
      'status': 'Reviewed',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: UserAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // Result Overview
            const Text(
              'Result Overview',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),

            const SizedBox(height: 12),

            // Mark Entry Statistics
            const Text(
              'Mark Entry',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),

            const SizedBox(height: 12),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 2.2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: const [
                ResultStatCard(
                  title: 'Pending',
                  value: '18',
                ),
                ResultStatCard(
                  title: 'Approved',
                  value: '0',
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Examination and Class Selection
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ResultExamDropdown(
                    selectedExamId: selectedExamId,
                    onChanged: (examId) {
                      setState(() {
                        selectedExamId = examId;
                      });
                    },
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ResultClassDropdown(
                    selectedClassId: selectedClassId,
                    onChanged: (classId) {
                      setState(() {
                        selectedClassId = classId;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

           ////ekhane class wise supabase theke student list, subject onujayee mark ante hobe. table na ki onnokisu use korbo?



// Student Marks Entry Table
            const Text(
              'Student Marks Entry',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),

            const SizedBox(height: 12),

            const MarkTable(),

            const SizedBox(height: 24),
            // Student Results
            const Text(
              'Student Results',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),

            const SizedBox(height: 12),

            ResultApproveCard(
              resultData: resultData,
            ),

            const SizedBox(height: 24),

            // Management Actions
            const Text(
              'Management Actions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),

            const SizedBox(height: 12),





            ResultActionCard(
              icon: Icons.bar_chart_rounded,
              iconBgColor: const Color(0xFFECFDF5),
              iconColor: const Color(0xFF10B981),
              title: 'Result Summary',
              subtitle: 'View result statistics',
              onTap: () {
                // TODO: Navigate to Result Summary Screen.
              },
            ),
          ],
        ),
      ),
    );
  }
}
