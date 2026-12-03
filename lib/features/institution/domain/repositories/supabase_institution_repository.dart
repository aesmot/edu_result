import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/models/institution_info_mapper.dart';
import '../../domain/models/institution_info.dart';
import '../../domain/repositories/institution_repository.dart';
/// Reads and writes the single `institution_settings` row in Supabase.
///
/// Errors are not caught here; they propagate to the provider so the UI can
/// show a message. RLS allows every signed-in user to read, but only admins
/// can write.
class SupabaseInstitutionRepository implements InstitutionRepository {
  SupabaseInstitutionRepository(this._client);

  final SupabaseClient _client;

  static const String _table = 'institution_settings';

  @override
  Future<InstitutionInfo?> fetch() async {
    final row = await _client
        .from(_table)
        .select()
        .eq('id', InstitutionInfoMapper.rowId)
        .maybeSingle();

    return row == null ? null : InstitutionInfoMapper.fromJson(row);
  }

  @override
  Future<void> save(InstitutionInfo info) async {
    // The fixed id makes upsert create the row on first save and update it
    // afterwards, so callers never need to know which case applies.
    await _client.from(_table).upsert(InstitutionInfoMapper.toJson(info));
  }
}
