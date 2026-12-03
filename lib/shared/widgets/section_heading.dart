
import 'package:material_ui/material_ui.dart';

import '../../core/constant/app_colors.dart';

class SectionHeading extends StatelessWidget {
  final String title;
  final IconData icon;

  const SectionHeading({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 22,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
