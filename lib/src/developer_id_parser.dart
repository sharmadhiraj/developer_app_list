import "models/developer_app_list_exception.dart";

/// Turns what users copy from a store (an ID, a name or a developer URL) into a clean ID.
class DeveloperIdParser {
  const DeveloperIdParser._();

  /// Play Store developer ID or name from `7308236621174667518`, `Google LLC`
  /// or `https://play.google.com/store/apps/dev?id=7308236621174667518`.
  static String playStore(String input) {
    final String trimmed = input.trim();
    final String id = trimmed.startsWith("http")
        ? Uri.parse(trimmed).queryParameters["id"] ?? ""
        : trimmed;
    if (id.isEmpty) {
      throw DeveloperAppListException("Invalid Play Store developer: $input");
    }
    return id;
  }

  /// Numeric App Store developer ID from `1671444635`, `id1671444635`,
  /// `zipoapps/id1671444635` or a full developer URL.
  static String appStore(String input) {
    final String path = input.trim().split(RegExp("[?#]")).first;
    final String lastSegment = path.split("/").where((s) => s.isNotEmpty).last;
    final String id = lastSegment.replaceFirst(RegExp("^id"), "");
    if (BigInt.tryParse(id) == null) {
      throw DeveloperAppListException("Invalid App Store developer: $input");
    }
    return id;
  }
}
