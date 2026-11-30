import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/models/mark_edit.dart';
import '../../domain/models/result_class.dart';
import '../../domain/models/result_publish_status.dart';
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


  /// Upserts marks on the unique key (student, class_subject, examination).
  Future<void> saveMarks({
    required String examinationId,
    required List<MarkEntryInput> entries,
  }) async {
    final userId = _client.auth.currentUser?.id;
    final now = DateTime.now().toUtc().toIso8601String();

    try {
      await _client.from('marks').upsert(
        [
          for (final e in entries)
            {
              'student_id': e.studentId,
              'class_subject_id': e.classSubjectId,
              'examination_id': examinationId,
              'mcq_marks': e.mcq,
              'written_marks': e.written,
              'practical_marks': e.practical,
              'created_by': userId,
              'updated_at': now,
            },
        ],
        onConflict: 'student_id,class_subject_id,examination_id',
      );
    } on PostgrestException catch (e) {
      throw Exception('Failed to save marks: ${e.message}');
    }
  }
}