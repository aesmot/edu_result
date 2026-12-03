import '../../domain/models/result_class.dart';
import '../../domain/repositories/result_class_repository.dart';
import '../datasources/result_class_remote_data_source.dart';

/// Implements the result class repository.
class ResultClassRepositoryImpl implements ResultClassRepository {
  final ResultClassRemoteDataSource _remoteDataSource;

  ResultClassRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<ResultClass>> getClasses() {
    return _remoteDataSource.getClasses();
  }
}
