

import 'package:flutter/material.dart';
import 'package:result_management_system/features/action_management/screen/result_approval&mark_entry/widget/mark_entry_table/student_row.dart';
import 'package:result_management_system/features/action_management/screen/result_approval&mark_entry/widget/mark_entry_table/table_header.dart';

import '../../../../../mark_entry/presentation/widgets/mark_entry_table_header.dart';

class MarkTable extends StatelessWidget {
  const MarkTable({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              TableHeader(),
              StudentRow(),
              StudentRow(),
              StudentRow(),
            ],
          ),
        ),
      ),
    );
  }
}
