
import 'package:supabase_flutter/supabase_flutter.dart';

/// Handles authentication and profile queries through Supabase.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._supabase);

  final SupabaseClient _supabase;

  /// Registers a new teacher using email and password.
  Future<void> signUp({
    required String name,
    required String identifier,
    required String password,
  }) async {
    final email = identifier.trim().toLowerCase();

    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'name': name.trim(),
      },
    );

    final user = response.user;

    if (user == null) {
      throw Exception('Signup failed. Please try again.');
    }

    // New teacher accounts require admin approval.
    await _supabase.from('profiles').upsert({
      'user_id': user.id,
      'role': 'teacher',
      'approval_status': 'pending',
    });

    // Save the teacher's additional profile information.
    await _supabase.from('teacher_profiles').insert({
      'user_id': user.id,
      'full_name': name.trim(),
      'email': email,
    });
  }

  /// Authenticates the user and validates role and approval status.
  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );

    final user = response.user;

    if (user == null) {
      throw Exception('Login failed. Please try again.');
    }

    try {
      return await _getRoleForUser(user.id);
    } catch (_) {
      // Clear the session when access validation fails.
      try {
        await _supabase.auth.signOut();
      } catch (_) {
        // Preserve the original validation error.
      }

      rethrow;
    }
  }

  /// Restores the role for the currently authenticated user.
  Future<String?> restoreSession() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      return null;
    }

    try {
      return await _getRoleForUser(user.id);
    } catch (_) {
      try {
        await _supabase.auth.signOut();
      } catch (_) {
        // Preserve the original validation error.
      }

      rethrow;
    }
  }

  /// Retrieves and validates the user's role and approval status.
  Future<String> _getRoleForUser(String userId) async {
    final profile = await _supabase
        .from('profiles')
        .select('role, approval_status')
        .eq('user_id', userId)
        .maybeSingle();

    if (profile == null) {
      throw Exception('No profile found for this account.');
    }

    final role = (profile['role'] as String?)
        ?.trim()
        .toLowerCase();

    final approvalStatus = (profile['approval_status'] as String?)
        ?.trim()
        .toLowerCase();

    if (role != 'admin' && role != 'teacher') {
      throw Exception('No valid role assigned to this account.');
    }

    if (role == 'teacher' && approvalStatus != 'approved') {
      throw Exception(
        'Your account is awaiting admin approval.',
      );
    }

    return role!;
  }

  /// Signs out the currently authenticated user.
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}
