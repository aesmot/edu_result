import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Validation result
class MarkValidation {
  const MarkValidation({
    this.rows = const [],
    this.errorMessage,
  });

  final List<Map<String, dynamic>> rows;
  final String? errorMessage;

  bool get hasError => errorMessage != null;
}

class MarkService {
  static SupabaseClient get _db => Supabase.instance.client;

  /// Fetch saved marks
  static Future<Map<int, Map<String, dynamic>>> fetch({
    required String examinationId,
    required int classSubjectId,
  }) async {
    final rows = await _db
        .from('marks')
        .select(
      'student_id, mcq_marks, written_marks, practical_marks',
    )
        .eq('examination_id', examinationId)
        .eq('class_subject_id', classSubjectId);

    return {
      for (final r in rows)
        (r['student_id'] as num).toInt(): Map<String, dynamic>.from(r),
    };
  }

  /// Fetch admin-configured mark distribution from Supabase
  static Future<Map<String, int>> fetchMarkConfiguration({
    required int classSubjectId,
  }) async {
    final row = await _db
        .from('class_subjects')
        .select('mcq_max, written_max, practical_max')
        .eq('class_subject_id', classSubjectId)
        .single();

    return {
      'mcq': (row['mcq_max'] as num?)?.toInt() ?? 0,
      'theory': (row['written_max'] as num?)?.toInt() ?? 0,
      'practical': (row['practical_max'] as num?)?.toInt() ?? 0,
    };
  }

  /// Parse and validate single component mark against Supabase max
  static ({num? value, bool ok, String? message}) _parseComponent({
    required String text,
    required int max,
    required String label,
  }) {
    final t = text.trim();

    if (t.isEmpty) {
      return (value: null, ok: true, message: null);
    }

    if (max <= 0) {
      return (
      value: null,
      ok: false,
      message: '$label মার্ক সর্বোচ্চ $max',
      );
    }

    final value = num.tryParse(t);

    if (value == null || value < 0 || value > max) {
      return (
      value: null,
      ok: false,
      message: '$label মার্ক সর্বোচ্চ $max',
      );
    }

    return (value: value, ok: true, message: null);
  }

  /// Build rows using Supabase mark limits
  static MarkValidation buildRows({
    required List<
        ({
        int studentId,
        String roll,
        String mcq,
        String theory,
        String practical,
        })>
    students,
    required String examinationId,
    required int classSubjectId,
    required int mcqMax,
    required int theoryMax,
    required int practicalMax,
  }) {
    final rows = <Map<String, dynamic>>[];
    final errors = <String>[];

    final uid = _db.auth.currentUser?.id;
    final now = DateTime.now().toUtc().toIso8601String();

    for (final s in students) {
      final mcq = _parseComponent(
        text: s.mcq,
        max: mcqMax,
        label: 'MCQ',
      );
      final theory = _parseComponent(
        text: s.theory,
        max: theoryMax,
        label: 'Theory',
      );
      final practical = _parseComponent(
        text: s.practical,
        max: practicalMax,
        label: 'Practical',
      );

      final allEmpty = mcq.value == null &&
          theory.value == null &&
          practical.value == null;

      if (!mcq.ok || !theory.ok || !practical.ok) {
        final reason =
            mcq.message ?? theory.message ?? practical.message ?? '';
        errors.add('রোল ${s.roll}: $reason');
        continue;
      }

      if (allEmpty) continue;

      rows.add({
        'student_id': s.studentId,
        'class_subject_id': classSubjectId,
        'examination_id': examinationId,
        'mcq_marks': mcq.value,
        'written_marks': theory.value,
        'practical_marks': practical.value,
        'created_by': uid,
        'updated_at': now,
      });
    }

    if (errors.isNotEmpty) {
      return MarkValidation(
        errorMessage: errors.join('\n'),
      );
    }

    if (rows.isEmpty) {
      return const MarkValidation(
        errorMessage: 'কোনো ছাত্রের মার্ক লেখা হয়নি',
      );
    }

    return MarkValidation(rows: rows);
  }

  /// Save marks
  static Future<void> save(
      List<Map<String, dynamic>> rows,
      ) async {
    await _db.from('marks').upsert(
      rows,
      onConflict: 'student_id,class_subject_id,examination_id',
    );
  }
}
