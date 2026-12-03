import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/models/result_publish_status.dart';

/// Reads and writes the publish status of a class result (`result_status`).
///
/// Kept apart from `ResultRemoteDataSource` so marks and publishing can
/// change independently.
class ResultStatusRemoteDataSource {
  ResultStatusRemoteDataSource(this._client);

  final SupabaseClient _client;

  /// Reads the status row; no row means the result was never submitted.
  Future<ResultPublishStatus> getPublishStatus({
    required int classId,
    required String examinationId,
  }) async {
    try {
      final row = await _client
          .from('result_status')
          .select('status')
          .eq('examination_id', examinationId)
          .eq('class_id', classId)
          .maybeSingle();

      return ResultPublishStatus.fromDb(row?['status'] as String?);
    } on PostgrestException catch (e) {
      throw Exception('Failed to load publish status: ${e.message}');
    }
  }

  /// Upserts on (examination, class) so the first publish creates the row.
  Future<void> publishResult({
    required int classId,
    required String examinationId,
  }) async {
    final now = DateTime.now().toUtc().toIso8601String();

    try {
      await _client.from('result_status').upsert(
        {
          'examination_id': examinationId,
          'class_id': classId,
          'status': ResultPublishStatus.published.name,
          'published_by': _client.auth.currentUser?.id,
          'published_at': now,
          'updated_at': now,
        },
        onConflict: 'examination_id,class_id',
      );
    } on PostgrestException catch (e) {
      throw Exception('Failed to publish result: ${e.message}');
    }
  }
}
