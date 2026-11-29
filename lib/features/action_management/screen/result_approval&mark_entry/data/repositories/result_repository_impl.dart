import '../../domain/models/class_result_sheet.dart';
import '../../domain/models/result_publish_status.dart';
import '../../domain/repositories/result_repository.dart';
import '../datasources/result_remote_data_source.dart';
import '../../domain/models/mark_edit.dart';

/// Supabase-backed implementation of [ResultRepository].
class ResultRepositoryImpl implements ResultRepository {
  ResultRepositoryImpl(this._remoteDataSource);

  final ResultRemoteDataSource _remoteDataSource;

  @override
  Future<ClassResultSheet> getClassResultSheet({
    required int classId,
    required String examinationId,
  }) {
    return _remoteDataSource.getClassResultSheet(
      classId: classId,
      examinationId: examinationId,
    );
  }

  @override
  Future<void> saveMarks({
    required String examinationId,
    required List<MarkEntryInput> entries,
  }) {
    return _remoteDataSource.saveMarks(
      examinationId: examinationId,
      entries: entries,
    );
  }
  ////
  @override
  Future<ResultPublishStatus> getPublishStatus({
    required int classId,
    required String examinationId,
  }) {
    return _remoteDataSource.getPublishStatus(
      classId: classId,
      examinationId: examinationId,
    );
  }

  @override
  Future<void> publishResult({
    required int classId,
    required String examinationId,
  }) {
    return _remoteDataSource.publishResult(
      classId: classId,
      examinationId: examinationId,
    );
  }

}