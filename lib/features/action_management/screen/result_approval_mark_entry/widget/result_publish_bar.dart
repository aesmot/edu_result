
import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';

import '../domain/models/class_result_sheet.dart';
import '../domain/models/mark_edit.dart';

/// Publish action below the table.
///
/// Enabled only when every entry is complete, no edit is in progress and the
/// result is not already published, so the admin cannot publish half-entered
/// marks or publish the same result twice.
class ResultPublishBar extends StatelessWidget {
  const ResultPublishBar({
    super.key,
    required this.sheet,
    required this.isEditing,
    required this.isPublished,
    required this.onPublish,
  });

  final ClassResultSheet sheet;
  final bool isEditing;

  /// True when `result_status` is already `published` for this exam + class.
  final bool isPublished;
  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) {
    final canPublish = sheet.isComplete && !isEditing && !isPublished;

    return Row(
      children: [
        Expanded(
          child: Text(
            _helperText(),
            style: AppTypography.bodySmall.copyWith(
              color: (canPublish || isPublished)
                  ? AppColors.success
                  : AppColors.textSecondary,
            ),
          ),
        ),
        FilledButton.icon(
          onPressed: canPublish ? () => _confirm(context) : null,
          icon: Icon(
            isPublished
                ? Icons.check_circle_outline
                : Icons.publish_outlined,
          ),
          label: Text(isPublished ? 'Already Published' : 'Publish Result'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            // Already published: keep a clear green "done" look even though
            // the button is disabled, instead of the default grey.
            disabledBackgroundColor: isPublished
                ? AppColors.success.withValues(alpha: 0.12)
                : null,
            disabledForegroundColor: isPublished ? AppColors.success : null,
          ),
        ),
      ],
    );
  }

  String _helperText() {
    if (isPublished) return 'This result is already published.';
    if (isEditing) return 'Save or cancel your edits before publishing.';
    if (!sheet.isComplete) {
      return '${sheet.pendingEntries} entries still need marks.';
    }
    return 'All marks entered. Ready to publish.';
  }

  Future<void> _confirm(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Publish result?'),
        content: const Text(
          'After publishing, teachers will no longer be able to change '
              'these marks.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Publish'),
          ),
        ],
      ),
    );

    if (confirmed == true) onPublish();
  }
}
