import '../../../action_management/screen/result_approval_mark_entry/domain/models/class_result_sheet.dart';
import 'class_result_summary.dart';

/// One subject line of the result card.
///
/// Holds references to the existing sheet models instead of copying their
/// fields, so the card can never drift from the main result sheet.
class ResultCardSubjectLine {
  const ResultCardSubjectLine({
    required this.subject,
    required this.mark,
    this.highest,
    this.result,
  });

  /// Subject name and the admin-configured maxima.
  final ResultSubject subject;

  /// Components obtained by this student.
  final SubjectMark mark;

  /// Highest subject total in the class; `null` when nobody has marks.
  final num? highest;

  /// Grade of this subject; `null` when the subject has no full marks.
  final SubjectResult? result;

  /// Subject total of this student; `null` when nothing is entered.
  num? get total => mark.total;
}

/// Everything one student's result card needs, for both screen and PDF.
///
/// Built by `ResultCardBuilder` from the class result, so the card only
/// arranges numbers the main result table already calculated.
class ResultCardData {
  const ResultCardData({
    required this.row,
    required this.lines,
    required this.totalStudents,
    required this.className,
    required this.examLabel,
  });

  /// The student's calculated row: total, GPA, grade, pass/fail and merit.
  final StudentResultRow row;

  /// One line per subject of the class, in the class subject order.
  final List<ResultCardSubjectLine> lines;

  /// Number of students in the class, for "merit X out of N".
  final int totalStudents;

  final String className;
  final String examLabel;

  // --- Column visibility ---
  // A component column is shown only if at least one subject of the class
  // has a maximum for it, the same rule the mark entry and the table use.

  bool get showMcq => lines.any((line) => line.subject.mcqMax > 0);

  bool get showWritten => lines.any((line) => line.subject.writtenMax > 0);

  bool get showPractical => lines.any((line) => line.subject.practicalMax > 0);
}
