import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/models/result_class.dart';

/// Handles remote class data retrieval from Supabase.
class ResultClassRemoteDataSource {
  final SupabaseClient _client;

  ResultClassRemoteDataSource(this._client);

  /// Fetches all available classes.
  Future<List<ResultClass>> getClasses() async {
    try {
      final response = await _client
          .from('classes')
          .select('class_id, class_name')
          .order('class_id');

      return (response as List)
          .map(
            (row) => ResultClass.fromJson(
          row as Map<String, dynamic>,
        ),
      )
          .toList();
    } on PostgrestException catch (e) {
      throw Exception('Class আনতে সমস্যা হয়েছে: ${e.message}');
    }
  }
}