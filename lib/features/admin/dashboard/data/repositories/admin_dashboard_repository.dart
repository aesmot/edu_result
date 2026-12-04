import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../domain/models/admin_dashboard_stats_model.dart';

class AdminDashboardRepository {
  final SupabaseClient _supabaseClient;

  AdminDashboardRepository(this._supabaseClient);

  Future<AdminDashboardStatsModel> fetchDashboardStats() async {
    try {
      // Fetch only row counts from Supabase.
      final studentsCount =
      await _supabaseClient.from('students').count();

      final subjectsCount =
      await _supabaseClient.from('subjects').count();

      final resultsCount =
      await _supabaseClient.from('marks').count();

      final examinationsCount =
      await _supabaseClient.from('examinations').count();

      return AdminDashboardStatsModel(
        totalStudents: studentsCount,
        totalSubjects: subjectsCount,
        totalResults: resultsCount,
        totalExaminations: examinationsCount,
      );
    } catch (e) {
      debugPrint('Admin Dashboard Error: $e');
      throw Exception('ড্যাশবোর্ড ডাটা আনতে সমস্যা হয়েছে: $e');
    }
  }
}