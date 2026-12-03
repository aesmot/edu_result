import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../subject/domain/models/subject.dart'; // path মিলিয়ে নিন
import '../providers/subject_marks_edit_provider.dart'; // path মিলিয়ে নিন
import 'subject_edit_card_widget.dart';
import 'subject_view_card_widget.dart';

class SubjectItemCard extends ConsumerWidget {
  final Subject subject;
  final int classNum; // classId

  const SubjectItemCard({
    super.key,
    required this.subject,
    required this.classNum,
  });

  String _fmt(double? v) {
    if (v == null) return '0';
    return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  }

  String _subtitle() {
    final parts = <String>[];
    if ((subject.mcqMax ?? 0) > 0) parts.add('MCQ ${_fmt(subject.mcqMax)}');
    if ((subject.writtenMax ?? 0) > 0) {
      parts.add('Written ${_fmt(subject.writtenMax)}');
    }
    if ((subject.practicalMax ?? 0) > 0) {
      parts.add('Practical ${_fmt(subject.practicalMax)}');
    }
    if (parts.isEmpty) return 'Marks এখনো ঠিক করা হয়নি';

    final total = (subject.mcqMax ?? 0) +
        (subject.writtenMax ?? 0) +
        (subject.practicalMax ?? 0);
    return '${parts.join(', ')} = Total ${_fmt(total)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = subjectMarksKey(classNum, subject.id);
    final edit = ref.watch(subjectMarksEditProvider(key));
    final notifier = ref.read(subjectMarksEditProvider(key).notifier);

    if (edit.isEditing) {
      return SubjectEditCardWidget(
        subjectName: subject.name,
        mcq: edit.mcq,
        written: edit.written,
        practical: edit.practical,
        total: edit.total,
        isSaving: edit.isSaving,
        error: edit.error,
        onMcqChanged: notifier.setMcq,
        onWrittenChanged: notifier.setWritten,
        onPracticalChanged: notifier.setPractical,
        onSavePressed: () => notifier.save(
          classId: classNum,
          subjectId: subject.id,
        ),
        onCancelPressed: notifier.cancel,
      );
    }

    return SubjectViewCardWidget(
      subjectName: subject.name,
      subtitle: _subtitle(),
      onTap: () {
        debugPrint('Selected: ${subject.name} for Class $classNum');
      },
      onEditPressed: () => notifier.startEdit(subject),
    );
  }
}
