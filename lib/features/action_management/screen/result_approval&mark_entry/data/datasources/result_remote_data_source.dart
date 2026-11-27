
import 'package:supabase_flutter/supabase_flutter.dart';

class ResultRemoteDataSource {
  final SupabaseClient _client;

  ResultRemoteDataSource(this._client);

  Future<List<Map<String, dynamic>>> getClassResults({
    required int classId,
    required String examinationId,
  }) async {
    try {
      // 1. Fetch active students of selected class.
      final studentResponse = await _client
          .from('students')
          .select('student_id, roll_number, student_name')
          .eq('class_id', classId)
          .eq('is_active', true)
          .order('roll_number');

      final students = List<Map<String, dynamic>>.from(
        studentResponse,
      );

      if (students.isEmpty) return [];

      // 2. Fetch subjects and maximum marks of selected class.
      final subjectResponse = await _client
          .from('class_subjects')
          .select('''
            class_subject_id,
            subject_id,
            mcq_max,
            written_max,
            practical_max,
            subjects (
              subject_name
            )
          ''')
          .eq('class_id', classId)
          .order('class_subject_id');

      final subjects = List<Map<String, dynamic>>.from(
        subjectResponse,
      );

      if (subjects.isEmpty) {
        return students.map((student) {
          return {
            ...student,
            'subjects': <Map<String, dynamic>>[],
          };
        }).toList();
      }

      // 3. Fetch marks for selected examination.
      final studentIds = students
          .map((student) => student['student_id'] as int)
          .toList();

      final classSubjectIds = subjects
          .map((subject) => subject['class_subject_id'] as int)
          .toList();

      final marksResponse = await _client
          .from('marks')
          .select('''
            student_id,
            class_subject_id,
            written_marks,
            mcq_marks,
            practical_marks
          ''')
          .eq('examination_id', examinationId)
          .inFilter('student_id', studentIds)
          .inFilter('class_subject_id', classSubjectIds);

      final marks = List<Map<String, dynamic>>.from(
        marksResponse,
      );

      // 4. Attach subject-wise marks to each student.
      return students.map((student) {
        final studentId = student['student_id'];

        final studentSubjects = subjects.map((subject) {
          final classSubjectId = subject['class_subject_id'];

          final mark = marks.where((item) {
            return item['student_id'] == studentId &&
                item['class_subject_id'] == classSubjectId;
          }).firstOrNull;

          return {
            ...subject,
            'written_marks': mark?['written_marks'],
            'mcq_marks': mark?['mcq_marks'],
            'practical_marks': mark?['practical_marks'],
          };
        }).toList();

        return {
          ...student,
          'subjects': studentSubjects,
        };
      }).toList();
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch class results: ${e.message}');
    }
  }
}
