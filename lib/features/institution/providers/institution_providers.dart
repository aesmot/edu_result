import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/repositories/supabase_institution_repository.dart';
import '../domain/models/institution_info.dart';
import '../domain/repositories/institution_repository.dart';

/// Repository used by the institution notifier; override it in tests.
final institutionRepositoryProvider = Provider<InstitutionRepository>((ref) {
  return SupabaseInstitutionRepository(Supabase.instance.client);
});

/// Institution details printed on result cards.
///
/// The state is `null` when an admin has not entered the details yet, which
/// tells the UI to open the setup form instead of the PDF preview.
final institutionProvider =
AsyncNotifierProvider<InstitutionNotifier, InstitutionInfo?>(
  InstitutionNotifier.new,
  // Fail fast. Riverpod 3 silently retries failed providers with backoff,
  // which keeps the settings form from opening while the real error
  // (for example an RLS denial) stays hidden from the admin.
  retry: (retryCount, error) => null,
);

class InstitutionNotifier extends AsyncNotifier<InstitutionInfo?> {
  @override
  Future<InstitutionInfo?> build() {
    return ref.watch(institutionRepositoryProvider).fetch();
  }

  /// Saves [info] and updates the cached state.
  ///
  /// Failures are rethrown instead of stored in [state]. That keeps the last
  /// good details on screen and lets the form dialog show the error and stay
  /// open for a retry.
  Future<void> save(InstitutionInfo info) async {
    await ref.read(institutionRepositoryProvider).save(info);
    if (!ref.mounted) return;
    state = AsyncData(info);
  }
}
