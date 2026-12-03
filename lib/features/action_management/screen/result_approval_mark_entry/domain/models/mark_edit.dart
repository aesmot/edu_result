import 'class_result_sheet.dart';

/// The three mark components a subject can have.
enum MarkComponent { mcq, written, practical }

/// Identifies one editable input: student × subject × component.
///
/// A named record gives value equality for free, so it can be used as a
/// `Map` / `ValueKey` key without a hand-written `==`.
typedef MarkCellKey = ({
int studentId,
int classSubjectId,
MarkComponent component,
});

extension MarkComponentLabel on MarkComponent {
  String get label => switch (this) {
    MarkComponent.mcq => 'MCQ',
    MarkComponent.written => 'Theory',
    MarkComponent.practical => 'Prac.',
  };
}

extension ResultSubjectComponents on ResultSubject {
  num maxOf(MarkComponent component) => switch (component) {
    MarkComponent.mcq => mcqMax,
    MarkComponent.written => writtenMax,
    MarkComponent.practical => practicalMax,
  };

  /// Components with a maximum above zero; only these get an input box.
  List<MarkComponent> get components => [
    for (final c in MarkComponent.values)
      if (maxOf(c) > 0) c,
  ];
}

extension SubjectMarkComponents on SubjectMark {
  num? valueOf(MarkComponent component) => switch (component) {
    MarkComponent.mcq => mcq,
    MarkComponent.written => written,
    MarkComponent.practical => practical,
  };
}

/// Completion statistics used by the toolbar and the publish bar.
extension ClassResultSheetProgress on ClassResultSheet {
  int get totalEntries => students.length * subjects.length;

  /// A student × subject entry is complete when every configured component
  /// has a value. Subjects without any component count as complete.
  int get completedEntries {
    var count = 0;
    for (final student in students) {
      for (final subject in subjects) {
        final mark = student.markFor(subject.classSubjectId);
        if (subject.components.every((c) => mark.valueOf(c) != null)) {
          count++;
        }
      }
    }
    return count;
  }

  int get pendingEntries => totalEntries - completedEntries;

  bool get isComplete => totalEntries > 0 && pendingEntries == 0;
}

/// One validated row ready to be upserted into `marks`.
class MarkEntryInput {
  const MarkEntryInput({
    required this.studentId,
    required this.classSubjectId,
    this.mcq,
    this.written,
    this.practical,
  });

  final int studentId;
  final int classSubjectId;
  final num? mcq;
  final num? written;
  final num? practical;
}

/// Outcome of validating the edited cells.
class MarkValidationResult {
  const MarkValidationResult({required this.entries, required this.errors});

  final List<MarkEntryInput> entries;
  final List<String> errors;

  bool get hasErrors => errors.isNotEmpty;
}
