/// Institution details printed on every result card.
///
/// Stored as a single row in `institution_settings` and edited by admins.
class InstitutionInfo {
  const InstitutionInfo({
    required this.name,
    required this.address,
    required this.principalName,
  });

  final String name;
  final String address;

  /// Printed under the principal's signature line on the result card.
  final String principalName;
}
