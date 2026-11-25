
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../features/student/presentation/providers/student_provider.dart';
import '../controllers/mark_service.dart';
import '../controllers/student_marks_ui.dart';

/// Provider arguments
typedef MarkEntryArgs = ({
String examinationId,
int classSubjectId,
int classId,
});

/// Save result
class MarkSaveResult {
  const MarkSaveResult.success(this.message) : ok = true;
  const MarkSaveResult.failure(this.message) : ok = false;

  final bool ok;
  final String message;
}

/// Mark entry screen state
class MarkEntryState {
  const MarkEntryState({
    required this.students,
    required this.isEditing,
    required this.mcqMax,
    required this.theoryMax,
    required this.practicalMax,
    this.isSaving = false,
    this.tick = 0,
  });

  final List<StudentMarksUI> students;
  final bool isEditing;
  final bool isSaving;
  final int tick;

  // Admin configured mark distribution
  final int mcqMax;
  final int theoryMax;
  final int practicalMax;

  bool get showMcq => mcqMax > 0;
  bool get showTheory => theoryMax > 0;
  bool get showPractical => practicalMax > 0;

  MarkEntryState copyWith({
    bool? isEditing,
    bool? isSaving,
    int? tick,
  }) {
    return MarkEntryState(
      students: students,
      isEditing: isEditing ?? this.isEditing,
      isSaving: isSaving ?? this.isSaving,
      tick: tick ?? this.tick,
      mcqMax: mcqMax,
      theoryMax: theoryMax,
      practicalMax: practicalMax,
    );
  }

  /// Calculate total using enabled components only
  int? totalOf(StudentMarksUI s) {
    final values = <num>[];

    if (mcqMax > 0) {
      final value = num.tryParse(s.mcqController.text.trim());
      if (value != null) values.add(value);
    }

    if (theoryMax > 0) {
      final value = num.tryParse(s.theoryController.text.trim());
      if (value != null) values.add(value);
    }

    if (practicalMax > 0) {
      final value = num.tryParse(s.practicalController.text.trim());
      if (value != null) values.add(value);
    }

    if (values.isEmpty) return null;

    return values.fold<num>(0, (a, b) => a + b).toInt();
  }

  /// Students with at least one entered mark
  int get enteredCount =>
      students.where((s) => totalOf(s) != null).length;
}

class MarkEntryNotifier extends AsyncNotifier<MarkEntryState> {
  MarkEntryNotifier(this.args);

  final MarkEntryArgs args;

  String _fmt(dynamic v) => v == null
      ? ''
      : (v as num).toString().replaceAll(RegExp(r'\.0$'), '');

  @override
  Future<MarkEntryState> build() async {
    // 1. Load admin mark configuration
    final configuration =
    await MarkService.fetchMarkConfiguration(
      classSubjectId: args.classSubjectId,
    );

    final mcqMax = configuration['mcq'] ?? 0;
    final theoryMax = configuration['theory'] ?? 0;
    final practicalMax = configuration['practical'] ?? 0;

    // 2. Load students
    final serverStudents =
    await ref.read(
      studentsByClassProvider(args.classId).future,
    );

    final students = [
      for (final s in serverStudents)
        StudentMarksUI(
          roll: s.rollNumber,
          name: s.name,
          mcq: '',
          theory: '',
          practical: '',
          studentId: s.id,
        ),
    ];

    // Dispose controllers when provider is disposed
    ref.onDispose(() {
      for (final s in students) {
        s.dispose();
      }
    });

    // 3. Load saved marks
    final saved = await MarkService.fetch(
      examinationId: args.examinationId,
      classSubjectId: args.classSubjectId,
    );

    for (final s in students) {
      final r = saved[s.studentId];

      if (r == null) continue;

      s.mcqController.text = _fmt(r['mcq_marks']);
      s.theoryController.text = _fmt(r['written_marks']);
      s.practicalController.text = _fmt(r['practical_marks']);
    }

    // 4. Return complete state
    return MarkEntryState(
      students: students,
      isEditing: saved.isEmpty,
      mcqMax: mcqMax,
      theoryMax: theoryMax,
      practicalMax: practicalMax,
    );
  }

  void _emit(
      MarkEntryState Function(MarkEntryState s) change,
      ) {
    if (!ref.mounted) return;

    final current = state.value;
    if (current == null) return;

    state = AsyncData(change(current));
  }

  void markChanged() {
    _emit((s) => s.copyWith(tick: s.tick + 1));
  }

  void toggleEditing() {
    _emit((s) => s.copyWith(
      isEditing: !s.isEditing,
    ));
  }

  Future<MarkSaveResult> save() async {
    final current = state.value;

    if (current == null) {
      return const MarkSaveResult.failure(
        'ডেটা এখনও লোড হয়নি',
      );
    }

    if (current.isSaving) {
      return const MarkSaveResult.failure(
        'সেভ চলছে, একটু অপেক্ষা করুন',
      );
    }

    // 5. Validate using admin configured limits
    final result = MarkService.buildRows(
      students: [
        for (final s in current.students)
          (
          studentId: s.studentId,
          roll: s.roll,
          mcq: s.mcqController.text,
          theory: s.theoryController.text,
          practical: s.practicalController.text,
          ),
      ],
      examinationId: args.examinationId,
      classSubjectId: args.classSubjectId,
      mcqMax: current.mcqMax,
      theoryMax: current.theoryMax,
      practicalMax: current.practicalMax,
    );

    if (result.hasError) {
      return MarkSaveResult.failure(
        result.errorMessage!,
      );
    }

    _emit((s) => s.copyWith(isSaving: true));

    try {
      await MarkService.save(result.rows);

      _emit((s) => s.copyWith(
        isSaving: false,
        isEditing: false,
      ));

      return MarkSaveResult.success(
        '${result.rows.length} জনের মার্ক সেভ হয়েছে',
      );
    } catch (e) {
      _emit((s) => s.copyWith(isSaving: false));

      return MarkSaveResult.failure(
        'সেভ করতে সমস্যা: $e',
      );
    }
  }
}

final markEntryProvider = AsyncNotifierProvider.autoDispose
    .family<MarkEntryNotifier, MarkEntryState, MarkEntryArgs>(
  MarkEntryNotifier.new,
);
