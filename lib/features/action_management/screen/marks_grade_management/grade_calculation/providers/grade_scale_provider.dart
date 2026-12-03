
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


import '../ data/repositories/grade_scale_repository_impl.dart';
import '../domain/models/grade_scale.dart';
import '../domain/repositories/grade_scale_repository.dart';

/// Provides the Supabase-backed grade scale repository.
final gradeScaleRepositoryProvider = Provider<GradeScaleRepository>((ref) {
  return GradeScaleRepositoryImpl(Supabase.instance.client);
});

/// Holds the grade scale list loaded from Supabase.
final gradeScaleProvider =
AsyncNotifierProvider<GradeScaleNotifier, List<GradeScale>>(
  GradeScaleNotifier.new,
);

/// Loads and saves the grade scale.
class GradeScaleNotifier extends AsyncNotifier<List<GradeScale>> {
  GradeScaleRepository get _repository => ref.read(gradeScaleRepositoryProvider);

  @override
  Future<List<GradeScale>> build() {
    return ref.watch(gradeScaleRepositoryProvider).getGradeScales();
  }

  /// Saves only the rows that changed.
  ///
  /// Why no `AsyncError` on failure: that would replace the visible table with
  /// an error screen. Instead the list is re-synced from the server (so the UI
  /// reflects what was actually stored after a partial save) and the error is
  /// rethrown for the caller to display.
  Future<void> saveGradeScales(List<GradeScale> edited) async {
    final current = {
      for (final scale in state.value ?? const <GradeScale>[]) scale.id: scale,
    };
    final changed = edited.where((scale) {
      final old = current[scale.id];
      return old == null || _differs(old, scale);
    }).toList();

    if (changed.isEmpty) return;

    try {
      await _repository.updateGradeScales(changed);
    } catch (_) {
      await _syncFromServer();
      rethrow;
    }
    if (!ref.mounted) return;
    state = AsyncData(edited);
  }

  /// Reloads the list, keeping the previous data visible while loading.
  /// Reloads grade scales without hiding the currently visible data.
  Future<void> refreshGrades() async {
    try {
      final fresh = await _repository.getGradeScales();

      if (!ref.mounted) return;

      state = AsyncData(fresh);
    } catch (_) {
      // Keep the previous data visible if refresh fails.
      rethrow;
    }
  }

  Future<void> _syncFromServer() async {
    try {
      final fresh = await _repository.getGradeScales();
      if (ref.mounted) state = AsyncData(fresh);
    } catch (_) {
      // Keep last known data; the caller reports the original save error.
    }
  }

  bool _differs(GradeScale a, GradeScale b) =>
      a.minMarks != b.minMarks ||
          a.maxMarks != b.maxMarks ||
          a.gradePoint != b.gradePoint;
}

/// Edit-mode flag for the grade screen. autoDispose so it resets on leaving.
final gradeScaleEditModeProvider =
NotifierProvider.autoDispose<GradeScaleEditModeNotifier, bool>(
  GradeScaleEditModeNotifier.new,
);

class GradeScaleEditModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void startEditing() => state = true;

  void cancelEditing() => state = false;

  void finishEditing() => state = false;
}
