import "package:http/http.dart" as http;

import "developer_id_parser.dart";
import "models/app_details.dart";
import "models/app_store.dart";
import "models/store_app.dart";
import "sources/app_store_source.dart";
import "sources/play_store_source.dart";
import "sources/store_http_client.dart";

/// Lists a developer's apps on Google Play and the App Store, and fetches app details.
///
/// ```dart
/// final apps = DeveloperAppList();
/// final list = await apps.fromPlayStore("7308236621174667518");
/// final details = await apps.detailsOf(list.first);
/// ```
class DeveloperAppList {
  /// Two-letter store country, e.g. "us". Affects availability and prices.
  final String country;

  /// Language code for store text, e.g. "en". Used by Google Play.
  final String language;

  final StoreHttpClient _client;
  late final PlayStoreSource _playStore = PlayStoreSource(_client);
  late final AppStoreSource _appStore = AppStoreSource(_client);

  /// Creates a lister. Pass [client] to customize or mock HTTP.
  DeveloperAppList({
    this.country = "us",
    this.language = "en",
    http.Client? client,
  }) : _client = StoreHttpClient(client);

  /// Apps of a Google Play developer, from its numeric ID, name or developer URL.
  Future<List<StoreApp>> fromPlayStore(String developer) async {
    return _playStore.listApps(
      DeveloperIdParser.playStore(developer),
      country,
      language,
    );
  }

  /// Apps of an App Store developer, from its numeric ID or developer URL.
  Future<List<StoreApp>> fromAppStore(String developer) async {
    return _appStore.listApps(DeveloperIdParser.appStore(developer), country);
  }

  /// Apps from both stores, Google Play first. Pass at least one developer.
  Future<List<StoreApp>> fromBothStores({
    String? playStoreDeveloper,
    String? appStoreDeveloper,
  }) async {
    final List<List<StoreApp>> lists = await Future.wait([
      if (playStoreDeveloper != null) fromPlayStore(playStoreDeveloper),
      if (appStoreDeveloper != null) fromAppStore(appStoreDeveloper),
    ]);
    return lists.expand((apps) => apps).toList();
  }

  /// Description, dates, screenshots and more for [app] from its own store.
  Future<AppDetails> detailsOf(StoreApp app) {
    return switch (app.store) {
      AppStore.playStore => _playStore.details(app, country, language),
      AppStore.appStore => _appStore.details(app, country),
    };
  }

  /// Releases the HTTP client.
  void close() => _client.close();
}
