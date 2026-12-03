import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Currently selected examination and class on the admin result screen.
@immutable
class ResultFilter {
  const ResultFilter({this.examinationId, this.classId});

  final String? examinationId;
  final int? classId;

  bool get isComplete => examinationId != null && classId != null;
}

/// Holds the dropdown selections so the screen needs no local state.
class ResultFilterNotifier extends Notifier<ResultFilter> {
  @override
  ResultFilter build() => const ResultFilter();

  void selectExam(String? examinationId) {
    state = ResultFilter(examinationId: examinationId, classId: state.classId);
  }

  void selectClass(int? classId) {
    state = ResultFilter(
      examinationId: state.examinationId,
      classId: classId,
    );
  }
}

final resultFilterProvider =
NotifierProvider.autoDispose<ResultFilterNotifier, ResultFilter>(
  ResultFilterNotifier.new,
);
