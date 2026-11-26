import "dart:convert";

import "../models/app_details.dart";
import "../models/app_store.dart";
import "../models/developer_app_list_exception.dart";
import "../models/store_app.dart";
import "nested_list_reader.dart";
import "store_http_client.dart";

/// Reads apps from Google Play store pages, which have no public API.
class PlayStoreSource {
  static final RegExp _dataBlock = RegExp(
    r"AF_initDataCallback\(\{key: 'ds:\d+', hash: '[^']*', data:(.*?), sideChannel:",
    dotAll: true,
  );

  final StoreHttpClient _client;

  /// Creates a source that fetches with [client].
  const PlayStoreSource(this._client);

  /// Apps published by the developer with numeric or name [developerId].
  Future<List<StoreApp>> listApps(
    String developerId,
    String country,
    String language,
  ) async {
    final bool isNumeric = BigInt.tryParse(developerId) != null;
    final Uri uri = Uri.https(
      "play.google.com",
      isNumeric ? "store/apps/dev" : "store/apps/developer",
      {"id": developerId, "hl": language, "gl": country},
    );
    final List<Object?> blocks = _dataBlocksOf(await _client.getText(uri));
    final List<Object?> items =
        blocks.map(_findAppItems).nonNulls.firstOrNull ??
            (throw const DeveloperAppListException(
              "No apps found. Check the developer ID.",
            ));
    return items.map(_toStoreApp).nonNulls.toList();
  }

  /// Full details of [app].
  Future<AppDetails> details(
    StoreApp app,
    String country,
    String language,
  ) async {
    final Uri uri = Uri.https("play.google.com", "store/apps/details", {
      "id": app.id,
      "hl": language,
      "gl": country,
    });
    final List<Object?> blocks = _dataBlocksOf(await _client.getText(uri));
    final Object? page = blocks
        .map((block) => block.read<List>([1, 2]))
        .where((page) => page.read<String>([77, 0]) == app.id)
        .firstOrNull;
    if (page == null) {
      throw DeveloperAppListException(
        "Details of ${app.id} were not found on Google Play.",
      );
    }
    return _toAppDetails(page, app);
  }

  static List<Object?> _dataBlocksOf(String html) {
    return [
      for (final RegExpMatch match in _dataBlock.allMatches(html))
        _tryDecode(match.group(1)!),
    ];
  }

  static Object? _tryDecode(String json) {
    try {
      return jsonDecode(json);
    } on FormatException {
      return null;
    }
  }

  static List<Object?>? _findAppItems(Object? block) {
    final List<Object?>? sections = block.read<List<Object?>>([0, 1, 0]);
    for (final Object? section in sections ?? const <Object?>[]) {
      final List<Object?>? items = section.read<List<Object?>>([0]);
      if (items == null || items.isEmpty) {
        continue;
      }
      if (items.first.read<String>([0, 0]) != null) {
        return items;
      }
      if (items.first.read<String>([0, 0, 0]) != null) {
        return items.map((item) => item.read<Object?>([0])).toList();
      }
    }
    return null;
  }

  static StoreApp? _toStoreApp(Object? item) {
    final String? id = item.read<String>([0, 0]);
    final String? name = item.read<String>([3]);
    if (id == null || name == null) {
      return null;
    }
    return StoreApp(
      id: id,
      name: name,
      category: item.read<String>([5]) ?? "",
      developerName: item.read<String>([14]) ?? "",
      rating: double.tryParse(item.read<String>([4, 0]) ?? "") ?? 0,
      iconUrl: item.read<String>([1, 3, 2]) ?? "",
      url: "https://play.google.com/store/apps/details?id=$id",
      store: AppStore.playStore,
      isFree: (item.read<String>([7]) ?? "").isEmpty,
    );
  }

  static AppDetails _toAppDetails(Object? page, StoreApp app) {
    final int? priceMicros = page.read<int>([57, 0, 0, 0, 0, 1, 0, 0]);
    return AppDetails(
      app: app,
      description: _plainText(page.read<String>([72, 0, 1])),
      releaseNotes: _plainText(page.read<String>([144, 1, 1])),
      version: page.read<String>([140, 0, 0, 0]),
      releaseDate: _dateOf(page.read<int>([10, 1, 0])),
      updatedDate: _dateOf(page.read<int>([145, 0, 1, 0])),
      ratingCount: page.read<int>([51, 2, 1]),
      price: priceMicros == null ? null : priceMicros / 1000000,
      currency: page.read<String>([57, 0, 0, 0, 0, 1, 0, 1]),
      screenshotUrls: _screenshotUrls(page),
      minimumOsVersion: page.read<String>([140, 1, 1, 0, 0, 1]),
      contentRating: page.read<String>([9, 0]),
      installs: page.read<String>([13, 0]),
    );
  }

  static DateTime? _dateOf(int? epochSeconds) {
    return epochSeconds == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(epochSeconds * 1000, isUtc: true);
  }

  static List<String> _screenshotUrls(Object? page) {
    final List<Object?> screenshots =
        page.read<List<Object?>>([78, 0]) ?? const <Object?>[];
    return screenshots.map((s) => s.read<String>([3, 2])).nonNulls.toList();
  }

  static String? _plainText(String? html) {
    return html
        ?.replaceAll(RegExp(r"<br\s*/?>"), "\n")
        .replaceAll(RegExp("<[^>]+>"), "")
        .replaceAll("&#39;", "'")
        .replaceAll("&quot;", '"')
        .replaceAll("&lt;", "<")
        .replaceAll("&gt;", ">")
        .replaceAll("&amp;", "&");
  }
}
