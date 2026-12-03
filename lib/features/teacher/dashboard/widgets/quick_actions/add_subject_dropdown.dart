
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constant/app_colors.dart'; // আপনার আসল path অনুযায়ী মিলিয়ে নিন
import '../../provider/teacher_class_provider.dart';

/// "+ Subject" বাটন। চাপলে ক্লাসে যোগ করা যায় এমন বিষয়ের তালিকা খোলে।
class AddSubjectDropdown extends StatelessWidget {
  const AddSubjectDropdown({
    super.key,
    required this.options,
    required this.enabled,
    required this.onSelected,
  });

  final List<SubjectOption> options;
  final bool enabled;
  final void Function(int classSubjectId) onSelected;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: PopupMenuButton<int>(
        enabled: enabled,
        padding: EdgeInsets.zero,
        tooltip: 'সাবজেক্ট যোগ করুন',
        color: AppColors.cardBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        onSelected: onSelected,
        itemBuilder: (context) => options
            .map(
              (s) => PopupMenuItem<int>(
            value: s.classSubjectId,
            child: Text(
              s.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        )
            .toList(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primarySoft),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add, size: 14, color: AppColors.primary),
              SizedBox(width: 2),
              Text(
                'Subject',
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
