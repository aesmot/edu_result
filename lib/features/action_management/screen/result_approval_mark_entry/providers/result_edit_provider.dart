import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/class_result_sheet.dart';
import '../domain/models/mark_edit.dart';
import '../services/mark_draft_validator.dart';
import 'result_filter_provider.dart';
import 'result_provider.dart';

@immutable
class ResultEditState {
  const ResultEditState({this.isEditing = false, this.isSaving = false});

  final bool isEditing;
  final bool isSaving;

  ResultEditState copyWith({bool? isEditing, bool? isSaving}) {
    return ResultEditState(
      isEditing: isEditing ?? this.isEditing,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

/// Result of a save attempt, shown to the user in a snackbar.
class ResultSaveOutcome {
  const ResultSaveOutcome.success(this.message) : ok = true;
  const ResultSaveOutcome.failure(this.message) : ok = false;

  final bool ok;
  final String message;
}

/// Owns the view ⇄ edit mode of the admin result table.
///
/// Typed values live in [_edits] instead of one `TextEditingController` per
/// cell (hundreds in a big class). Writing to the map triggers no rebuild,
/// so typing stays smooth.
class ResultEditNotifier extends Notifier<ResultEditState> {
  final Map<MarkCellKey, String> _edits = {};

  @override
  ResultEditState build() {
    // Switching exam/class mid-edit would save into the wrong sheet.
    ref.listen(resultFilterProvider, (previous, next) {
      _edits.clear();
      state = const ResultEditState();
    });
    return const ResultEditState();
  }

  void startEditing() {
    _edits.clear();
    state = state.copyWith(isEditing: true);
  }

  void cancel() {
    _edits.clear();
    state = const ResultEditState();
  }

  void setValue(MarkCellKey key, String text) {
    _edits[key] = text;
  }

  /// Validates only the touched cells, upserts them, then reloads the sheet.
  Future<ResultSaveOutcome> save({
    required ClassResultSheet sheet,
    required String examinationId,
  }) async {
    if (state.isSaving) {
      return const ResultSaveOutcome.failure('সেভ চলছে, একটু অপেক্ষা করুন');
    }

    final validation = MarkDraftValidator.validate(
      sheet: sheet,
      edits: Map.of(_edits),
    );

    if (validation.hasErrors) {
      return ResultSaveOutcome.failure(validation.errors.join('\n'));
    }

    if (validation.entries.isEmpty) {
      cancel();
      return const ResultSaveOutcome.success('কোনো পরিবর্তন নেই');
    }

    state = state.copyWith(isSaving: true);

    try {
      await ref.read(resultRepositoryProvider).saveMarks(
        examinationId: examinationId,
        entries: validation.entries,
      );

      if (!ref.mounted) {
        return const ResultSaveOutcome.success('নম্বর সেভ হয়েছে');
      }

      _edits.clear();
      state = const ResultEditState();
      ref.invalidate(classResultSheetProvider);

      return ResultSaveOutcome.success(
        '${validation.entries.length} টি এন্ট্রি সেভ হয়েছে',
      );
    } catch (e) {
      if (ref.mounted) state = state.copyWith(isSaving: false);
      return ResultSaveOutcome.failure('সেভ করতে সমস্যা: $e');
    }
  }
}

final resultEditProvider =
NotifierProvider.autoDispose<ResultEditNotifier, ResultEditState>(
  ResultEditNotifier.new,
);
