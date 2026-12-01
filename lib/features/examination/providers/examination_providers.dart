import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/datasources/examination_remote_data_source.dart';
import '../data/repositories/supabase_examination_repository.dart';
import '../domain/models/examination_model.dart';
import '../domain/repositories/examination_repository.dart';

final examinationRemoteDataSourceProvider =
    Provider<ExaminationRemoteDataSource>((ref) {
      return SupabaseExaminationRemoteDataSource(Supabase.instance.client);
    });

final examinationRepositoryProvider = Provider<ExaminationRepository>((ref) {
  final remoteDataSource = ref.watch(examinationRemoteDataSourceProvider);

  return SupabaseExaminationRepository(remoteDataSource);
});

final examinationsProvider = FutureProvider<List<ExaminationModel>>((
  ref,
) async {
  debugPrint('[ExaminationProvider] Fetch started');

  try {
    final repository = ref.watch(examinationRepositoryProvider);

    final examinations = await repository.getActiveExaminations().timeout(
      const Duration(seconds: 20),
    );

    debugPrint(
      '[ExaminationProvider] Received ${examinations.length} examinations',
    );

    return examinations;
  } catch (error, stackTrace) {
    debugPrint('[ExaminationProvider] ERROR: $error');
    debugPrintStack(stackTrace: stackTrace);
    rethrow;
  }
});
