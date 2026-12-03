import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../subject/domain/models/subject.dart'; // path মিলিয়ে নিন
import '../../../../subject/providers/admin_subject_provider.dart'; // path মিলিয়ে নিন

/// একটা subject card এর edit অবস্থা।
class SubjectMarksEditState {
  final bool isEditing;
  final bool isSaving;
  final String mcq;
  final String written;
  final String practical;
  final String? error;

  const SubjectMarksEditState({
    this.isEditing = false,
    this.isSaving = false,
    this.mcq = '0',
    this.written = '0',
    this.practical = '0',
    this.error,
  });

  /// তিনটা ঘরের যোগফল (ফাঁকা বা ভুল লেখা হলে ০ ধরা হয়)।
  double get total =>
      (double.tryParse(mcq) ?? 0) +
          (double.tryParse(written) ?? 0) +
          (double.tryParse(practical) ?? 0);

  SubjectMarksEditState copyWith({
    bool? isEditing,
    bool? isSaving,
    String? mcq,
    String? written,
    String? practical,
    String? error,
    bool clearError = false,
  }) {
    return SubjectMarksEditState(
      isEditing: isEditing ?? this.isEditing,
      isSaving: isSaving ?? this.isSaving,
      mcq: mcq ?? this.mcq,
      written: written ?? this.written,
      practical: practical ?? this.practical,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// family key: "classId_subjectId"
String subjectMarksKey(int classId, String subjectId) =>
    '${classId}_$subjectId';

class SubjectMarksEditNotifier extends Notifier<SubjectMarksEditState> {
  SubjectMarksEditNotifier(this.key);

  final String key;

  @override
  SubjectMarksEditState build() => const SubjectMarksEditState();

  String _fmt(double? v) {
    if (v == null) return '0';
    return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  }

  /// Edit শুরু: Supabase এর সংরক্ষিত মান ঘরে বসায়।
  void startEdit(Subject subject) {
    state = SubjectMarksEditState(
      isEditing: true,
      mcq: _fmt(subject.mcqMax),
      written: _fmt(subject.writtenMax),
      practical: _fmt(subject.practicalMax),
    );
  }

  void cancel() => state = const SubjectMarksEditState();

  void setMcq(String v) => state = state.copyWith(mcq: v, clearError: true);
  void setWritten(String v) =>
      state = state.copyWith(written: v, clearError: true);
  void setPractical(String v) =>
      state = state.copyWith(practical: v, clearError: true);

  /// Supabase এ সেভ। সফল হলে true।
  Future<bool> save({required int classId, required String subjectId}) async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      await ref.read(adminSubjectRepositoryProvider).updateMaxMarks(
        classId: classId,
        subjectId: int.parse(subjectId),
        mcq: double.tryParse(state.mcq) ?? 0,
        written: double.tryParse(state.written) ?? 0,
        practical: double.tryParse(state.practical) ?? 0,
      );
      ref.invalidate(adminClassSubjectsProvider);
      state = const SubjectMarksEditState();
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }
}

final subjectMarksEditProvider = NotifierProvider.autoDispose
    .family<SubjectMarksEditNotifier, SubjectMarksEditState, String>(
  SubjectMarksEditNotifier.new,
);
