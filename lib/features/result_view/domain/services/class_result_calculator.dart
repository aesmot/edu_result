import 'package:result_management_system/features/action_management/screen/marks_grade_management/grade_calculation/domain/models/grade_scale.dart';

import '../../../action_management/screen/result_approval_mark_entry/domain/models/class_result_sheet.dart';
import '../models/class_result_summary.dart';

/// Pure pass/fail, GPA and merit rules for a class. No Flutter or Supabase
/// imports, so it can be unit-tested.
abstract final class ClassResultCalculator {
  /// Class-level statistics for the admin overview card.
  ///
  /// A student passes only if every subject reaches [passPercent] of its
  /// full marks. [passPercent] comes from the admin's grade scale, so this
  /// rule always matches Grade Setup.
  static ClassResultSummary summarize(
      ClassResultSheet sheet, {
        required num passPercent,
      }) {
    final passed = sheet.students
        .where((student) => _passesAll(student, sheet.subjects, passPercent))
        .length;
    final total = sheet.students.length;

    return ClassResultSummary(
      totalStudents: total,
      passed: passed,
      failed: total - passed,
    );
  }

  /// Builds one result row per student.
  ///
  /// Merit order: total marks descending, then GPA descending, then roll
  /// (the sheet is already sorted by roll). Failed students get no merit.
  static List<StudentResultRow> buildRows(
      ClassResultSheet sheet, {
        required num passPercent,
        required List<GradeScale> scales,
      }) {
    final results = [
      for (final student in sheet.students)
        _evaluate(student, sheet.subjects, passPercent, scales),
    ];

    final ranking = [
      for (var i = 0; i < results.length; i++)
        if (results[i].passed) i,
    ]..sort((a, b) {
      final byTotal = results[b].total.compareTo(results[a].total);
      if (byTotal != 0) return byTotal;
      final byGpa = results[b].gpa.compareTo(results[a].gpa);
      return byGpa != 0 ? byGpa : a.compareTo(b);
    });

    final meritByIndex = {
      for (var rank = 0; rank < ranking.length; rank++) ranking[rank]: rank + 1,
    };

    return [
      for (var i = 0; i < results.length; i++)
        StudentResultRow(
          student: results[i].student,
          total: results[i].total,
          passed: results[i].passed,
          gpa: results[i].gpa,
          grade: results[i].grade,
          merit: meritByIndex[i],
          subjectResults: results[i].subjectResults,
        ),
    ];
  }

  /// Pass/fail, GPA, letter grade and per-subject grades of one student.
  ///
  /// A missing mark counts as 0: published results are complete, so this
  /// only guards against bad data instead of crashing.
  static ({
  StudentClassResult student,
  num total,
  bool passed,
  double gpa,
  String grade,
  Map<int, SubjectResult> subjectResults,
  }) _evaluate(
      StudentClassResult student,
      List<ResultSubject> subjects,
      num passPercent,
      List<GradeScale> scales,
      ) {
    final total = student.totalMarks ?? 0;
    final subjectResults =
    _subjectResultsOf(student, subjects, passPercent, scales);

    // Why: any failed subject forces GPA 0.00, so no averaging is needed.
    if (!_passesAll(student, subjects, passPercent)) {
      return (
      student: student,
      total: total,
      passed: false,
      gpa: 0.0,
      grade: _letterFor(0, scales),
      subjectResults: subjectResults,
      );
    }

    // Why: the GPA reuses the per-subject points, so the result card and the
    // GPA can never disagree.
    final points = [
      for (final result in subjectResults.values) result.point,
    ];
    final gpa = points.isEmpty
        ? 0.0
        : points.reduce((a, b) => a + b) / points.length;
    return (
    student: student,
    total: total,
    passed: true,
    gpa: gpa,
    grade: _letterFor(gpa, scales),
    subjectResults: subjectResults,
    );
  }

  /// Grade, point and pass flag of every subject of one student.
  ///
  /// Subjects without full marks are skipped, matching [_passesAll]. The pass
  /// check is the same `percent < passPercent` rule, so a subject marked
  /// failed here is exactly one that fails the student overall.
  static Map<int, SubjectResult> _subjectResultsOf(
      StudentClassResult student,
      List<ResultSubject> subjects,
      num passPercent,
      List<GradeScale> scales,
      ) {
    final results = <int, SubjectResult>{};
    for (final subject in subjects) {
      final full = subject.fullMarks;
      if (full <= 0) continue;
      final obtained = student.markFor(subject.classSubjectId).total ?? 0;
      final percent = obtained * 100 / full;
      final point = _pointFor(percent, scales);
      results[subject.classSubjectId] = SubjectResult(
        grade: _letterFor(point, scales),
        point: point,
        passed: percent >= passPercent,
      );
    }
    return results;
  }

  static bool _passesAll(
      StudentClassResult student,
      List<ResultSubject> subjects,
      num passPercent,
      ) {
    for (final subject in subjects) {
      final full = subject.fullMarks;
      if (full <= 0) continue;
      final obtained = student.markFor(subject.classSubjectId).total ?? 0;
      if (obtained * 100 / full < passPercent) return false;
    }
    return true;
  }

  /// Grade point of the highest band whose minimum the [percent] reaches.
  /// Uses `percent >= min` so decimal percentages never fall between bands.
  static double _pointFor(double percent, List<GradeScale> scales) {
    GradeScale? best;
    for (final scale in scales) {
      if (percent >= scale.minMarks &&
          (best == null || scale.minMarks > best.minMarks)) {
        best = scale;
      }
    }
    return best?.gradePoint ?? 0;
  }

  /// Letter of the highest grade point that does not exceed [gpa].
  static String _letterFor(double gpa, List<GradeScale> scales) {
    GradeScale? best;
    for (final scale in scales) {
      if (scale.gradePoint <= gpa + 1e-9 &&
          (best == null || scale.gradePoint > best.gradePoint)) {
        best = scale;
      }
    }
    return best?.grade ?? 'F';
  }
}
