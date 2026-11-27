
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/result_class_provider.dart';
import '../domain/models/result_class.dart';

/// Displays available classes and returns the selected class ID.
class ResultClassDropdown extends ConsumerWidget {
  final int? selectedClassId;
  final ValueChanged<int?> onChanged;

  const ResultClassDropdown({
    super.key,
    required this.selectedClassId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classesAsync = ref.watch(resultClassesProvider);

    return classesAsync.when(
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
            'Failed to load classes',
            style: TextStyle(
              fontSize: 12,
              color: Colors.red,
            ),
          ),
          TextButton(
            onPressed: () {
              ref.invalidate(resultClassesProvider);
            },
            child: const Text('Retry'),
          ),
        ],
      ),

      data: (classes) {
        if (classes.isEmpty) {
          return const Text(
            'No classes found',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          );
        }

        final validSelectedId = classes.any(
              (cls) => cls.classId == selectedClassId,
        )
            ? selectedClassId
            : null;

        return _buildDropdown(
          classes: classes,
          value: validSelectedId,
        );
      },
    );
  }

  /// Builds the class dropdown UI.
  Widget _buildDropdown({
    required List<ResultClass> classes,
    required int? value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Class',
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
            child: DropdownButton<int>(
              value: value,
              hint: const Text('Select Class'),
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

              items: classes.map((cls) {
                return DropdownMenuItem<int>(
                  value: cls.classId,
                  child: Text(
                    cls.className,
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
