

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/models/grade_scale.dart';
import '../../domain/models/grade_scale_exception.dart';
import '../../domain/repositories/grade_scale_repository.dart';

/// Supabase-backed [GradeScaleRepository] using the `grade_scales` table.
class GradeScaleRepositoryImpl implements GradeScaleRepository {
  GradeScaleRepositoryImpl(this._supabase);

  final SupabaseClient _supabase;

  static const String _tableName = 'grade_scales';

  @override
  Future<List<GradeScale>> getGradeScales() async {
    try {
      final rows = await _supabase
          .from(_tableName)
          .select()
          .order('min_marks', ascending: false);
      return rows.map(GradeScale.fromJson).toList();
    } catch (error, stackTrace) {
      _fail('load grade scales', error, stackTrace);
    }
  }

  @override
  Future<void> updateGradeScale(GradeScale gradeScale) async {
    try {
      final updated = await _supabase
          .from(_tableName)
          .update({
        'min_marks': gradeScale.minMarks,
        'max_marks': gradeScale.maxMarks,
        'grade_point': gradeScale.gradePoint,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      })
          .eq('id', gradeScale.id)
          .select('id');

      // Why: when RLS filters a row out, PostgREST returns success with zero
      // rows instead of an error, which would look like a silent save.
      if (updated.isEmpty) {
        throw GradeScaleException(
          'Grade ${gradeScale.grade} was not updated (no permission or row missing).',
        );
      }
    } on GradeScaleException {
      rethrow;
    } catch (error, stackTrace) {
      _fail('update grade ${gradeScale.grade}', error, stackTrace);
    }
  }

  @override
  Future<void> updateGradeScales(List<GradeScale> gradeScales) async {
    for (final gradeScale in gradeScales) {
      await updateGradeScale(gradeScale);
    }
  }

  /// Wraps any error in [GradeScaleException] while keeping the original stack.
  Never _fail(String action, Object error, StackTrace stackTrace) {
    final detail = error is PostgrestException ? error.message : error.toString();
    Error.throwWithStackTrace(
      GradeScaleException('Could not $action: $detail'),
      stackTrace,
    );
  }
}
