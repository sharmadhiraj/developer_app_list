import "dart:convert";

import "store_app.dart";

/// Full store page details of an app. Fields a store does not publish are null.
class AppDetails {
  /// The listing entry these details belong to.
  final StoreApp app;

  /// Full description.
  final String? description;

  /// Notes of the latest release.
  final String? releaseNotes;

  /// Latest version.
  final String? version;

  /// First release date.
  final DateTime? releaseDate;

  /// Date of the latest update.
  final DateTime? updatedDate;

  /// Number of user ratings.
  final int? ratingCount;

  /// Price in [currency], 0 when free.
  final double? price;

  /// ISO 4217 currency code of [price].
  final String? currency;

  /// Screenshot URLs.
  final List<String> screenshotUrls;

  /// Minimum supported OS version, e.g. "8.0" or "15.0".
  final String? minimumOsVersion;

  /// Age rating, e.g. "Everyone" or "4+".
  final String? contentRating;

  /// Install count text, e.g. "1,000,000+". Play Store only.
  final String? installs;

  /// Download size in bytes. App Store only.
  final int? fileSizeBytes;

  /// Creates [AppDetails].
  const AppDetails({
    required this.app,
    this.description,
    this.releaseNotes,
    this.version,
    this.releaseDate,
    this.updatedDate,
    this.ratingCount,
    this.price,
    this.currency,
    this.screenshotUrls = const [],
    this.minimumOsVersion,
    this.contentRating,
    this.installs,
    this.fileSizeBytes,
  });

  /// Returns these details as a JSON-encodable map.
  Map<String, dynamic> toJson() => {
        "app": app.toJson(),
        "description": description,
        "releaseNotes": releaseNotes,
        "version": version,
        "releaseDate": releaseDate?.toIso8601String(),
        "updatedDate": updatedDate?.toIso8601String(),
        "ratingCount": ratingCount,
        "price": price,
        "currency": currency,
        "screenshotUrls": screenshotUrls,
        "minimumOsVersion": minimumOsVersion,
        "contentRating": contentRating,
        "installs": installs,
        "fileSizeBytes": fileSizeBytes,
      };

  @override
  String toString() => jsonEncode(toJson());
}
