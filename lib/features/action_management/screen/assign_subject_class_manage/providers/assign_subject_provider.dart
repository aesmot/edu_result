import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/repositories/assign_subject_class_repository.dart';
import '../domain/models/assign_subject_teacher.dart';
import '../domain/repositories/assign_subject_repository.dart';

/// Assign সংক্রান্ত repository।
final assignSubjectRepositoryProvider =
Provider<AssignSubjectRepository>((ref) {
  return AssignSubjectClassRepository(Supabase.instance.client);
});

/// সব assignment এর সমতল তালিকা (teacher, ক্লাস, subject)।
final assignSubjectListProvider =
FutureProvider<List<AssignSubjectTeacher>>((ref) async {
  return ref.watch(assignSubjectRepositoryProvider).getAllAssignments();
});
