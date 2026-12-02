
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:result_management_system/features/teacher/model/teacher_model.dart';

// Provides a list of approved teachers.
final teacherListProvider =
FutureProvider.autoDispose<List<StaffModel>>((ref) async {
  final supabase = Supabase.instance.client;

  final response = await supabase
      .from('teacher_profiles')
      .select('*, profiles!inner(approval_status, role)')
      .eq('profiles.approval_status', 'approved')
      .eq('profiles.role', 'teacher')
      .order('full_name');

  return response.map((json) => StaffModel.fromJson(json)).toList();
});

// Handles teacher creation.
class TeacherNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<bool> addTeacher(StaffModel teacher) async {
    try {
      final supabase = Supabase.instance.client;

      await supabase.from('teacher_profiles').insert(teacher.toJson());

      ref.invalidate(teacherListProvider);
      return true;
    } catch (e, stackTrace) {
      debugPrint('Error adding teacher: $e');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }
}

final teacherControllerProvider =
NotifierProvider<TeacherNotifier, void>(TeacherNotifier.new);
