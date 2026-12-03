
import 'package:material_ui/material_ui.dart';

import '../grade_calculation/screens/grade_calculation_screen.dart';

class MarkGradeActionButtons extends StatelessWidget {
  final VoidCallback? onMarkTap;

  const MarkGradeActionButtons({
    super.key,
    this.onMarkTap,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        ElevatedButton.icon(
          onPressed: onMarkTap,
          icon: const Icon(Icons.edit_note_rounded, size: 18),
          label: const Text('Mark'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
            elevation: 1,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GradeCalculationScreen(),
              ),
            );
          },
          icon: const Icon(Icons.workspace_premium_rounded, size: 18),
          label: const Text('Grade Calculation'),
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF1E293B),
            side: const BorderSide(color: Color(0xFFCBD5E1)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }
}
