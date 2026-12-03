import '../models/institution_info.dart';

/// Contract for reading and saving the institution details.
///
/// The app keeps a single institution, so there is no id parameter.
abstract class InstitutionRepository {
  /// Returns the saved details, or `null` when an admin has not entered
  /// them yet. Callers use `null` to open the setup form.
  Future<InstitutionInfo?> fetch();

  /// Creates the details on first save, otherwise updates them.
  Future<void> save(InstitutionInfo info);
}
