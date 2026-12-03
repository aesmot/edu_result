import '../domain/models/class_result_sheet.dart';
import '../domain/models/mark_edit.dart';

/// Pure validation of edited mark cells (no Flutter, no Supabase).
///
/// Only cells the user touched are considered, and a row is emitted only when
/// its values really differ from the saved ones. This avoids rewriting
/// untouched rows (and their `created_by`) on every save.
abstract final class MarkDraftValidator {
  static MarkValidationResult validate({
    required ClassResultSheet sheet,
    required Map<MarkCellKey, String> edits,
  }) {
    final subjects = {for (final s in sheet.subjects) s.classSubjectId: s};
    final students = {for (final s in sheet.students) s.studentId: s};

    final touched = {
      for (final key in edits.keys)
        (studentId: key.studentId, classSubjectId: key.classSubjectId),
    };

    final entries = <MarkEntryInput>[];
    final errors = <String>[];

    for (final cell in touched) {
      final student = students[cell.studentId];
      final subject = subjects[cell.classSubjectId];
      if (student == null || subject == null) continue;

      final original = student.markFor(cell.classSubjectId);
      final values = <MarkComponent, num?>{};
      var hasError = false;

      for (final component in MarkComponent.values) {
        final key = (
        studentId: cell.studentId,
        classSubjectId: cell.classSubjectId,
        component: component,
        );

        final raw = edits[key];
        if (raw == null) {
          // Untouched component keeps its saved value (partial save).
          values[component] = original.valueOf(component);
          continue;
        }

        final text = raw.trim();
        if (text.isEmpty) {
          values[component] = null;
          continue;
        }

        final max = subject.maxOf(component);
        final parsed = num.tryParse(text);
        if (parsed == null || parsed < 0 || parsed > max) {
          errors.add(
            'রোল ${student.roll} · ${subject.name}: '
                '${component.label} মার্ক সর্বোচ্চ ${_fmt(max)}',
          );
          hasError = true;
          continue;
        }
        values[component] = parsed;
      }

      if (hasError) continue;

      final changed = MarkComponent.values.any(
            (c) => values[c] != original.valueOf(c),
      );
      if (!changed) continue;

      entries.add(
        MarkEntryInput(
          studentId: cell.studentId,
          classSubjectId: cell.classSubjectId,
          mcq: values[MarkComponent.mcq],
          written: values[MarkComponent.written],
          practical: values[MarkComponent.practical],
        ),
      );
    }

    return MarkValidationResult(
      // One invalid cell blocks the whole save, like the teacher screen.
      entries: errors.isEmpty ? entries : const [],
      errors: errors,
    );
  }

  static String _fmt(num value) =>
      value % 1 == 0 ? value.toInt().toString() : value.toString();
}
