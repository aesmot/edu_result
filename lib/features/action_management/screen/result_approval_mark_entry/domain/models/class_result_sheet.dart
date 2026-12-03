/// Marks obtained by one student in one subject, split by component.
///
/// A `null` component means "not entered yet" (partial save), which is
/// intentionally different from an explicit `0`.
class SubjectMark {
  const SubjectMark({this.mcq, this.written, this.practical});

  static const SubjectMark empty = SubjectMark();

  final num? mcq;
  final num? written;
  final num? practical;

  bool get isEntered => mcq != null || written != null || practical != null;

  /// Sum of the entered components only, or `null` when nothing is entered.
  num? get total {
    if (!isEntered) return null;
    return (mcq ?? 0) + (written ?? 0) + (practical ?? 0);
  }
}

/// A subject of the selected class together with its admin-configured maxima.
class ResultSubject {
  const ResultSubject({
    required this.classSubjectId,
    required this.name,
    this.mcqMax = 0,
    this.writtenMax = 0,
    this.practicalMax = 0,
  });

  final int classSubjectId;
  final String name;
  final num mcqMax;
  final num writtenMax;
  final num practicalMax;

  num get fullMarks => mcqMax + writtenMax + practicalMax;
}

/// One table row: a student and the marks for every subject of the class.
class StudentClassResult {
  const StudentClassResult({
    required this.studentId,
    required this.roll,
    required this.name,
    required this.marks,
  });

  final int studentId;
  final String roll;
  final String name;

  /// Keyed by `class_subject_id`.
  final Map<int, SubjectMark> marks;

  SubjectMark markFor(int classSubjectId) =>
      marks[classSubjectId] ?? SubjectMark.empty;

  /// Sum of all entered subject totals, or `null` if nothing is entered.
  ///
  /// Partial entry is allowed, so this is *not* a final result total.
  num? get totalMarks {
    num sum = 0;
    var hasAny = false;
    for (final mark in marks.values) {
      final total = mark.total;
      if (total == null) continue;
      sum += total;
      hasAny = true;
    }
    return hasAny ? sum : null;
  }
}

/// Everything the admin result table needs for one exam + class.
class ClassResultSheet {
  const ClassResultSheet({required this.subjects, required this.students});

  static const ClassResultSheet empty =
  ClassResultSheet(subjects: [], students: []);

  final List<ResultSubject> subjects;
  final List<StudentClassResult> students;

  bool get hasData => subjects.isNotEmpty && students.isNotEmpty;

  num get fullMarks =>
      subjects.fold<num>(0, (sum, subject) => sum + subject.fullMarks);
}
