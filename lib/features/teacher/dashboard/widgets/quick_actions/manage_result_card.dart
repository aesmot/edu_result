
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constant/app_colors.dart';

/// "Manage Results" কার্ড।
///
/// ক্লাস ও বিষয় দুটোই বাছা থাকলে নাম ও দুটি বাটন (Enter Marks, View Results)
/// পাশাপাশি দেখায়, নাহলে একটি নির্দেশনামূলক বার্তা দেখায়।
class ManageResultCard extends StatelessWidget {
  const ManageResultCard({
    super.key,
    required this.selectedClassName,
    required this.selectedSubjectName,
    required this.onEnterMarks,
    required this.onViewResults,
  });

  final String? selectedClassName;
  final String? selectedSubjectName;
  final VoidCallback onEnterMarks;
  final VoidCallback onViewResults;

  static final RoundedRectangleBorder _cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
    side: const BorderSide(color: AppColors.border),
  );

  @override
  Widget build(BuildContext context) {
    final hasSelection =
        selectedClassName != null && selectedSubjectName != null;

    if (!hasSelection) {
      return Card(
        elevation: 0,
        color: AppColors.cardBackground,
        surfaceTintColor: Colors.transparent,
        shape: _cardShape,
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.textMuted,
                size: 24,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Select a class and subject to manage results.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ক্লাস ও বিষয় বাছা থাকলে মূল কার্ড
    return Card(
      elevation: 0,
      color: AppColors.cardBackground,
      surfaceTintColor: Colors.transparent,
      shape: _cardShape,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ক্লাস ও বিষয়ের তথ্য
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.assignment_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedClassName!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        selectedSubjectName!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1, color: AppColors.divider),
            ),

            // দুই বাটন পাশাপাশি: বাঁয়ে Enter Marks, ডানে View Results
            Row(
              children: [
                // Primary action: Enter Marks
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onEnterMarks,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                    ),
                    icon: const Icon(Icons.edit_note, size: 18),
                    label: const Text(
                      'Enter Marks',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Secondary action: View Results
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onViewResults,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                    ),
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text(
                      'View Results',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
