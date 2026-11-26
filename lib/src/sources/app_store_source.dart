import "../models/app_details.dart";
import "../models/app_store.dart";
import "../models/developer_app_list_exception.dart";
import "../models/store_app.dart";
import "store_http_client.dart";

/// Reads apps from Apple's iTunes Lookup API.
class AppStoreSource {
  final StoreHttpClient _client;

  /// Creates a source that fetches with [client].
  const AppStoreSource(this._client);

  /// Apps published by the developer with numeric [developerId].
  Future<List<StoreApp>> listApps(String developerId, String country) async {
    final List<Map<String, dynamic>> results = await _lookup(
      {"id": developerId, "entity": "software", "limit": "200"},
      country,
    );
    return results.where(_isApp).map(_toStoreApp).toList();
  }

  /// Full details of [app].
  Future<AppDetails> details(StoreApp app, String country) async {
    final List<Map<String, dynamic>> results = await _lookup(
      {"id": app.id},
      country,
    );
    final Map<String, dynamic>? json = results.where(_isApp).firstOrNull;
    if (json == null) {
      throw DeveloperAppListException(
        "App ${app.id} was not found in the $country App Store.",
      );
    }
    return _toAppDetails(json, app);
  }

  Future<List<Map<String, dynamic>>> _lookup(
    Map<String, String> query,
    String country,
  ) async {
    final Uri uri = Uri.https("itunes.apple.com", "lookup", {
      ...query,
      "country": country,
    });
    final Map<String, dynamic> json = await _client.getJson(uri);
    return (json["results"] as List? ?? []).cast<Map<String, dynamic>>();
  }

  static bool _isApp(Map<String, dynamic> json) =>
      json["wrapperType"] == "software";

  static StoreApp _toStoreApp(Map<String, dynamic> json) {
    return StoreApp(
      id: "${json["trackId"]}",
      name: json["trackName"] as String? ?? "",
      category: json["primaryGenreName"] as String? ?? "",
      developerName: json["artistName"] as String? ?? "",
      rating: (json["averageUserRating"] as num?)?.toDouble() ?? 0,
      iconUrl: json["artworkUrl512"] as String? ?? "",
      url: json["trackViewUrl"] as String? ?? "",
      store: AppStore.appStore,
      isFree: ((json["price"] as num?) ?? 0) == 0,
    );
  }

  static AppDetails _toAppDetails(Map<String, dynamic> json, StoreApp app) {
    return AppDetails(
      app: app,
      description: json["description"] as String?,
      releaseNotes: json["releaseNotes"] as String?,
      version: json["version"] as String?,
      releaseDate: DateTime.tryParse("${json["releaseDate"]}"),
      updatedDate: DateTime.tryParse("${json["currentVersionReleaseDate"]}"),
      ratingCount: json["userRatingCount"] as int?,
      price: (json["price"] as num?)?.toDouble(),
      currency: json["currency"] as String?,
      screenshotUrls: (json["screenshotUrls"] as List? ?? []).cast<String>(),
      minimumOsVersion: json["minimumOsVersion"] as String?,
      contentRating: json["trackContentRating"] as String?,
      fileSizeBytes: int.tryParse("${json["fileSizeBytes"]}"),
    );
  }
}
