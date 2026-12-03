import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/datasources/result_remote_data_source.dart';
import '../data/datasources/result_status_remote_data_source.dart';
import '../data/repositories/result_repository_impl.dart';
import '../domain/models/class_result_sheet.dart';
import '../domain/models/result_publish_status.dart';
import '../domain/repositories/result_repository.dart';
import 'result_filter_provider.dart';

/// Data source for students, subjects and marks.
final resultRemoteDataSourceProvider = Provider<ResultRemoteDataSource>((ref) {
  return ResultRemoteDataSource(Supabase.instance.client);
});

/// Data source for `result_status` (publish / draft state of a class result).
final resultStatusRemoteDataSourceProvider =
Provider<ResultStatusRemoteDataSource>((ref) {
  return ResultStatusRemoteDataSource(Supabase.instance.client);
});

final resultRepositoryProvider = Provider<ResultRepository>((ref) {
  return ResultRepositoryImpl(
    ref.watch(resultRemoteDataSourceProvider),
    ref.watch(resultStatusRemoteDataSourceProvider),
  );
});

/// Result sheet for the selected exam + class.
///
/// Emits `null` until both dropdowns have a value, so the UI can show a
/// "select exam and class" hint instead of firing an invalid query.
final classResultSheetProvider =
FutureProvider.autoDispose<ClassResultSheet?>((ref) async {
  final examinationId = ref.watch(
    resultFilterProvider.select((filter) => filter.examinationId),
  );
  final classId = ref.watch(
    resultFilterProvider.select((filter) => filter.classId),
  );

  if (examinationId == null || classId == null) return null;

  return ref.watch(resultRepositoryProvider).getClassResultSheet(
    classId: classId,
    examinationId: examinationId,
  );
});

/// Publish status for the selected exam + class.
///
/// Falls back to draft until both dropdowns have a value.
final publishStatusProvider =
FutureProvider.autoDispose<ResultPublishStatus>((ref) async {
  final examinationId = ref.watch(
    resultFilterProvider.select((filter) => filter.examinationId),
  );
  final classId = ref.watch(
    resultFilterProvider.select((filter) => filter.classId),
  );

  if (examinationId == null || classId == null) {
    return ResultPublishStatus.draft;
  }

  return ref.watch(resultRepositoryProvider).getPublishStatus(
    classId: classId,
    examinationId: examinationId,
  );
});
