import '../../domain/models/class_result_sheet.dart';
import '../../domain/models/mark_edit.dart';
import '../../domain/models/result_publish_status.dart';
import '../../domain/repositories/result_repository.dart';
import '../datasources/result_remote_data_source.dart';
import '../datasources/result_status_remote_data_source.dart';

/// Supabase-backed implementation of [ResultRepository].
///
/// Marks go through [ResultRemoteDataSource]; publish status goes through
/// [ResultStatusRemoteDataSource].
class ResultRepositoryImpl implements ResultRepository {
  ResultRepositoryImpl(this._remoteDataSource, this._statusDataSource);

  final ResultRemoteDataSource _remoteDataSource;
  final ResultStatusRemoteDataSource _statusDataSource;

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
    return _statusDataSource.getPublishStatus(
      classId: classId,
      examinationId: examinationId,
    );
  }

  @override
  Future<void> publishResult({
    required int classId,
    required String examinationId,
  }) {
    return _statusDataSource.getPublishStatus(
      classId: classId,
      examinationId: examinationId,
    );
  }

}