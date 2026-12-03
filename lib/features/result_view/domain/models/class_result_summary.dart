import '../../../action_management/screen/result_approval_mark_entry/domain/models/class_result_sheet.dart';
import '../../../action_management/screen/result_approval_mark_entry/domain/models/result_publish_status.dart';

/// Pass/fail statistics of one class for one examination.
class ClassResultSummary {
  const ClassResultSummary({
    required this.totalStudents,
    required this.passed,
    required this.failed,
  });

  final int totalStudents;
  final int passed;
  final int failed;

  /// Pass percentage in the range 0–100; 0 for an empty class.
  double get passRate =>
      totalStudents == 0 ? 0 : passed * 100 / totalStudents;
}

/// Publish status of a class plus its statistics.
///
/// [summary] is `null` until the result is published, so unpublished
/// results never leak into the admin overview.
class ClassResultOverview {
  const ClassResultOverview({required this.status, this.summary});

  final ResultPublishStatus status;
  final ClassResultSummary? summary;
}

/// One student's grade in a single subject.
///
/// Computed by `ClassResultCalculator` from the admin's grade scale, so the
/// table, the result card and the PDF always show the same grade.
class SubjectResult {
  const SubjectResult({
    required this.grade,
    required this.point,
    required this.passed,
  });

  /// Letter grade of the subject (for example "A+").
  final String grade;

  /// Grade point of the subject (for example 5.00).
  final double point;

  /// Whether the subject reached the pass mark.
  final bool passed;
}

/// One student's final row in the class result table.
class StudentResultRow {
  const StudentResultRow({
    required this.student,
    required this.total,
    required this.passed,
    required this.gpa,
    required this.grade,
    this.merit,
    this.subjectResults = const {},
  });

  final StudentClassResult student;
  final num total;
  final bool passed;

  /// Average of subject grade points; 0.00 when any subject failed.
  final double gpa;

  /// Overall letter grade derived from [gpa].
  final String grade;

  /// Position among passed students; `null` for failed students.
  final int? merit;

  /// Grade of each subject, keyed by `class_subject_id`.
  ///
  /// Empty until `ClassResultCalculator` fills it.
  final Map<int, SubjectResult> subjectResults;
}

/// Everything the class result table needs.
class ClassResultDetail {
  const ClassResultDetail({required this.subjects, required this.rows});

  final List<ResultSubject> subjects;
  final List<StudentResultRow> rows;
}
