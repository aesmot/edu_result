
import '../../domain/models/institution_info.dart';



/// Converts `institution_settings` rows to [InstitutionInfo] and back.
///
/// This is the only place that knows the Supabase column names, so a
/// schema change never leaks into the domain or UI layers.
class InstitutionInfoMapper {
  InstitutionInfoMapper._();

  /// The table holds exactly one row, enforced by `CHECK (id = 1)`.
  static const int rowId = 1;

  static InstitutionInfo fromJson(Map<String, dynamic> json) {
    return InstitutionInfo(
      name: json['institution_name'] as String,
      address: json['address'] as String? ?? '',
      principalName: json['principal_name'] as String? ?? '',
    );
  }

  /// Builds the payload for an upsert. `updated_at` is set here because the
  /// database does not refresh it automatically.
  static Map<String, dynamic> toJson(InstitutionInfo info) {
    return {
      'id': rowId,
      'institution_name': info.name,
      'address': info.address,
      'principal_name': info.principalName,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }
}
