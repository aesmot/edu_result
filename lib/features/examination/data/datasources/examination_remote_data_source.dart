import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/models/examination_model.dart';

abstract class ExaminationRemoteDataSource {
  Future<List<ExaminationModel>> getActiveExaminations();
}

class SupabaseExaminationRemoteDataSource
    implements ExaminationRemoteDataSource {
  SupabaseExaminationRemoteDataSource(this._supabaseClient);

  final SupabaseClient _supabaseClient;

  @override
  Future<List<ExaminationModel>> getActiveExaminations() async {
    final response = await _supabaseClient
        .from('examinations')
        .select('id, name, academic_year')
        .eq('is_active', true)
        .order('academic_year', ascending: false)
        .order('name', ascending: true);

    return (response as List)
        .map((json) => ExaminationModel.fromJson(json))
        .toList();
  }
}
