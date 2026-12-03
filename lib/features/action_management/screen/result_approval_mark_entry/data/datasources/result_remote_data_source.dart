
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/models/class_result_sheet.dart';
import '../../domain/models/mark_edit.dart';
import '../../domain/models/result_publish_status.dart';
import '../../domain/models/result_sheet_mapper.dart';

/// Fetches students, class subjects and marks from Supabase, and saves marks.
class ResultRemoteDataSource {
  ResultRemoteDataSource(this._client);

  final SupabaseClient _client;

  /// Rows requested per page. Supabase truncates a single response at its
  /// row limit (1000 by default) without raising an error.
  static const int _pageSize = 1000;

  /// Reads every page of a query so no row is silently dropped.
  ///
  /// [buildQuery] must include an `order(...)` so pages never overlap or skip
  /// rows. The offset advances by the rows actually received and the loop
  /// ends on an empty page, so it stays correct even if the server limit is
  /// lower than [_pageSize].
  Future<PostgrestList> _fetchAll(
      PostgrestTransformBuilder<PostgrestList> Function() buildQuery,
      ) async {
    final rows = <Map<String, dynamic>>[];
    var from = 0;

    while (true) {
      final page = await buildQuery().range(from, from + _pageSize - 1);
      if (page.isEmpty) return rows;
      rows.addAll(page);
      from += page.length;
    }
  }

  Future<ClassResultSheet> getClassResultSheet({
    required int classId,
    required String examinationId,
  }) async {
    try {
      // --- Students & subjects (independent, so fetched in parallel) ---
      final results = await Future.wait<PostgrestList>([
        _fetchAll(
              () => _client
              .from('students')
              .select('student_id, roll_number, student_name')
              .eq('class_id', classId)
              .eq('is_active', true)
              .order('student_id'),
        ),
        _client
            .from('class_subjects')
            .select(
          'class_subject_id, mcq_max, written_max, practical_max, '
              'subjects(subject_name)',
        )
            .eq('class_id', classId)
            .order('class_subject_id'),
      ]);

      final studentRows = results[0];
      final subjectRows = results[1];

      if (studentRows.isEmpty || subjectRows.isEmpty) {
        return ResultSheetMapper.build(
          studentRows: studentRows,
          subjectRows: subjectRows,
          markRows: const [],
        );
      }

      // --- Marks ---
      // Filtering by class_subject_id alone is enough: every class_subject
      // belongs to this class. It also keeps the URL short for big classes.
      final classSubjectIds = subjectRows
          .map((row) => (row['class_subject_id'] as num).toInt())
          .toList();

      final markRows = await _fetchAll(
            () => _client
            .from('marks')
            .select(
          'student_id, class_subject_id, mcq_marks, written_marks, '
              'practical_marks',
        )
            .eq('examination_id', examinationId)
            .inFilter('class_subject_id', classSubjectIds)
            .order('mark_id'),
      );

      return ResultSheetMapper.build(
        studentRows: studentRows,
        subjectRows: subjectRows,
        markRows: markRows,
      );
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch class results: ${e.message}');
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

  // --- Publish status ---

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


}
