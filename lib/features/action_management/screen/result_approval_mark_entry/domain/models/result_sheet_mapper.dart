import '../../domain/models/class_result_sheet.dart';

/// Converts raw Supabase rows into typed domain models.
///
/// Kept in the data layer so `Map<String, dynamic>` never leaks upward.
abstract final class ResultSheetMapper {
  static ClassResultSheet build({
    required List<Map<String, dynamic>> studentRows,
    required List<Map<String, dynamic>> subjectRows,
    required List<Map<String, dynamic>> markRows,
  }) {
    final subjects = subjectRows.map(_subjectFromRow).toList();

    // Index marks once so building rows is O(students × subjects).
    final marksByKey = <(int, int), SubjectMark>{
      for (final row in markRows)
        (_toInt(row['student_id']), _toInt(row['class_subject_id'])):
        SubjectMark(
          mcq: row['mcq_marks'] as num?,
          written: row['written_marks'] as num?,
          practical: row['practical_marks'] as num?,
        ),
    };

    final students = studentRows.map((row) {
      final studentId = _toInt(row['student_id']);
      return StudentClassResult(
        studentId: studentId,
        roll: row['roll_number'].toString(),
        name: row['student_name'] as String? ?? '',
        marks: {
          for (final subject in subjects)
            subject.classSubjectId: marksByKey[(
            studentId,
            subject.classSubjectId,
            )] ??
                SubjectMark.empty,
        },
      );
    }).toList()
      ..sort(_compareRoll);

    return ClassResultSheet(subjects: subjects, students: students);
  }

  static ResultSubject _subjectFromRow(Map<String, dynamic> row) {
    final subject = row['subjects'];
    final name = subject is Map ? subject['subject_name'] as String? : null;

    return ResultSubject(
      classSubjectId: _toInt(row['class_subject_id']),
      name: name ?? 'Subject',
      mcqMax: row['mcq_max'] as num? ?? 0,
      writtenMax: row['written_max'] as num? ?? 0,
      practicalMax: row['practical_max'] as num? ?? 0,
    );
  }

  /// Sorts numerically ("2" before "10"); a text sort would misorder rolls.
  static int _compareRoll(StudentClassResult a, StudentClassResult b) {
    final x = int.tryParse(a.roll);
    final y = int.tryParse(b.roll);
    if (x != null && y != null) return x.compareTo(y);
    return a.roll.compareTo(b.roll);
  }

  static int _toInt(Object? value) => (value as num).toInt();
}
