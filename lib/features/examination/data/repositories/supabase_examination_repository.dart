import '../../domain/models/examination_model.dart';
import '../../domain/repositories/examination_repository.dart';
import '../datasources/examination_remote_data_source.dart';

class SupabaseExaminationRepository implements ExaminationRepository {
  SupabaseExaminationRepository(this._remoteDataSource);

  final ExaminationRemoteDataSource _remoteDataSource;

  @override
  Future<List<ExaminationModel>> getActiveExaminations() {
    return _remoteDataSource.getActiveExaminations();
  }
}
