import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';

/// Previous / next student switcher and the print button above the card.
///
/// A `null` [onPrevious] or [onNext] disables that arrow (first / last
/// student). Print stays disabled until the PDF step is wired.
class ResultCardNavBar extends StatelessWidget {
  const ResultCardNavBar({
    super.key,
    required this.position,
    required this.total,

    this.onPrevious,
    this.onNext,
    this.onPrint,
  });

  /// 1-based position of the shown student.
  final int position;

  /// Number of students in the class.
  final int total;

  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onPrint;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Previous student',
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Text(
          '$position / $total',
          style: AppTypography.bodyMedium
              .copyWith(color: AppColors.textPrimary),
        ),
        IconButton(
          tooltip: 'Next student',
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: onPrint,
          icon: const Icon(Icons.print_rounded),
          label: const Text('Print'),
        ),
      ],
    );
  }
}
