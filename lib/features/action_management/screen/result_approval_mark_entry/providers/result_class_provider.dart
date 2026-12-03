import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/datasources/result_class_remote_data_source.dart';
import '../data/repositories/result_class_repository_impl.dart';
import '../domain/models/result_class.dart';
import '../domain/repositories/result_class_repository.dart';

/// Provides the remote class data source.
final resultClassRemoteDataSourceProvider =
Provider<ResultClassRemoteDataSource>((ref) {
  return ResultClassRemoteDataSource(
    Supabase.instance.client,
  );
});

/// Provides the class repository.
final resultClassRepositoryProvider =
Provider<ResultClassRepository>((ref) {
  return ResultClassRepositoryImpl(
    ref.watch(resultClassRemoteDataSourceProvider),
  );
});

/// Fetches all classes from Supabase.
final resultClassesProvider =
FutureProvider<List<ResultClass>>((ref) async {
  return ref.watch(resultClassRepositoryProvider).getClasses();
});
