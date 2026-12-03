
import '../models/class_result_summary.dart';
import '../models/result_card_data.dart';

/// Arranges one student's result card from the already calculated class
/// result. This class contains pure Dart logic and can be unit-tested.
abstract final class ResultCardBuilder {
  /// Builds the result card for [studentId].
  ///
  /// Returns null if the student is not found in [detail], for example,
  /// after the class result has been reloaded.
  ///
  /// Subject lines preserve the subject order of the main result table.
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
          highest: _highestTotal(
            detail.rows,
            subject.classSubjectId,
          ),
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

  /// Finds a student's result row by student ID.
  static StudentResultRow? _findRow(
      List<StudentResultRow> rows,
      int studentId,
      ) {
    for (final row in rows) {
      if (row.student.studentId == studentId) {
        return row;
      }
    }

    return null;
  }

  /// Returns the highest subject total among students in the class.
  ///
  /// Students without entered marks are skipped instead of being counted
  /// as zero. Returns null when no student has marks for the subject.
  static num? _highestTotal(
      List<StudentResultRow> rows,
      int classSubjectId,
      ) {
    num? highest;

    for (final row in rows) {
      final total = row.student.markFor(classSubjectId).total;

      if (total == null) continue;

      if (highest == null || total > highest) {
        highest = total;
      }
    }

    return highest;
  }
}
