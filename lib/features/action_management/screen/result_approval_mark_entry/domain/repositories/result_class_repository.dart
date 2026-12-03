import '../models/result_class.dart';

/// Defines the contract for retrieving result classes.
abstract class ResultClassRepository {
  Future<List<ResultClass>> getClasses();
}
