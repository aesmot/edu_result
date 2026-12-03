import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constant/app_colors.dart';
import '../../../provider/teacher_class_provider.dart'; // ClassOption এখান থেকে আসে

/// ক্লাস যোগ করার dialog।
///
/// ব্যবহারকারী একটি ক্লাস বেছে "যোগ করুন" চাপলে ক্লাসের `id` (int) ফেরত আসে।
/// "বাতিল" চাপলে বা বাইরে ট্যাপ করলে `null` ফেরত আসে।
Future<int?> showAddClassDialog(
    BuildContext context,
    List<ClassOption> available,
    ) {
  int? chosen;

  return showDialog<int>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: const Text(
          'ক্লাস যোগ করুন',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.primarySoft),
          ),
          child: DropdownButton<int>(
            isExpanded: true,
            value: chosen,
            underline: const SizedBox.shrink(),
            borderRadius: BorderRadius.circular(12),
            dropdownColor: AppColors.cardBackground,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.primary,
            ),
            hint: const Text(
              'ক্লাস বাছুন',
              style: TextStyle(color: AppColors.textMuted),
            ),
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
            items: available
                .map((c) => DropdownMenuItem<int>(
              value: c.id,
              child: Text(c.name),
            ))
                .toList(),
            onChanged: (value) => setLocal(() => chosen = value),
          ),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বাতিল'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.border,
              disabledForegroundColor: AppColors.textMuted,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed:
            chosen == null ? null : () => Navigator.pop(ctx, chosen),
            child: const Text('যোগ করুন'),
          ),
        ],
      ),
    ),
  );
}
