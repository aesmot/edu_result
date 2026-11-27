
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../examination/providers/examination_providers.dart';

class ResultExamDropdown extends ConsumerWidget {
  final String? selectedExamId;
  final ValueChanged<String?> onChanged;

  const ResultExamDropdown({
    super.key,
    required this.selectedExamId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examinationsAsync = ref.watch(examinationsProvider);

    return examinationsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.only(top: 24),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),

      error: (error, stackTrace) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Failed to load exams',
            style: TextStyle(
              fontSize: 12,
              color: Colors.red,
            ),
          ),
          TextButton(
            onPressed: () {
              ref.invalidate(examinationsProvider);
            },
            child: const Text('Retry'),
          ),
        ],
      ),

      data: (examinations) {
        if (examinations.isEmpty) {
          return const Text(
            'No active examinations found',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          );
        }

        final validSelectedId = examinations.any(
              (exam) => exam.id == selectedExamId,
        )
            ? selectedExamId
            : null;

        return _buildDropdown(
          examinations: examinations,
          value: validSelectedId,
        );
      },
    );
  }

  Widget _buildDropdown({
    required List examinations,
    required String? value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Exam',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
          ),
        ),

        const SizedBox(height: 6),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.grey.shade300,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              hint: const Text('Select Exam'),
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF64748B),
              ),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF0F172A),
              ),
              items: examinations.map<DropdownMenuItem<String>>((exam) {
                return DropdownMenuItem<String>(
                  value: exam.id,
                  child: Text(
                    '${exam.name} (${exam.academicYear})',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
