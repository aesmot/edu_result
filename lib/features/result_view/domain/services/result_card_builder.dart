

import '../models/class_result_summary.dart';
import '../models/result_card_data.dart';

/// Arranges one student's result card from the already calculated class
/// result. Pure Dart, so it can be unit-tested.
abstract final class ResultCardBuilder {
  /// Builds the card of [studentId], or `null` if the student is not in
  /// [detail] (for example after the class result was reloaded).
  ///
  /// Subject lines keep the class subject order of the main result table.
  static ResultCardData? build(
      ClassResultDetail detail, {
        required int studentId,
        required String className,
        required String examLabel,
      }) {
    final row = _findRow(detail.rows, studentId);
    if (row == null) return null;

    final lines = [
      for (final subject in detail.subjects)
        ResultCardSubjectLine(
          subject: subject,
          mark: row.student.markFor(subject.classSubjectId),
          highest: _highestTotal(detail.rows, subject.classSubjectId),
          result: row.subjectResults[subject.classSubjectId],
        ),
    ];

    return ResultCardData(
      row: row,
      lines: lines,
      totalStudents: detail.rows.length,
      className: className,
      examLabel: examLabel,
    );
  }

  static StudentResultRow? _findRow(
      List<StudentResultRow> rows,
      int studentId,
      ) {
    for (final row in rows) {
      if (row.student.studentId == studentId) return row;
    }
    return null;
  }

  /// Highest subject total among all students of the class.
  ///
  /// Students with no marks entered are skipped instead of counted as 0, so
  /// "not entered yet" never looks like a real score. Returns `null` when
  /// nobody has marks for the subject.
  static num? _highestTotal(List<StudentResultRow> rows, int classSubjectId) {
    num? highest;
    for (final row in rows) {
      final total = row.student.markFor(classSubjectId).total;
      if (total == null) continue;
      if (highest == null || total > highest) highest = total;
    }
    return highest;
  }
}