import "dart:convert";

import "app_store.dart";

/// An app in a developer's store listing.
class StoreApp {
  /// Package name on Play Store, numeric track ID on App Store.
  final String id;

  /// Display name.
  final String name;

  /// Category or genre, e.g. "Business".
  final String category;

  /// Developer or publisher name.
  final String developerName;

  /// Average user rating from 0 to 5, or 0 when unrated.
  final double rating;

  /// App icon URL.
  final String iconUrl;

  /// Store page URL.
  final String url;

  /// Store the app is published on.
  final AppStore store;

  /// Whether the app is free to install.
  final bool isFree;

  /// Creates a [StoreApp].
  const StoreApp({
    required this.id,
    required this.name,
    required this.category,
    required this.developerName,
    required this.rating,
    required this.iconUrl,
    required this.url,
    required this.store,
    required this.isFree,
  });

  /// Returns a copy with the given fields replaced.
  StoreApp copyWith({
    String? id,
    String? name,
    String? category,
    String? developerName,
    double? rating,
    String? iconUrl,
    String? url,
    AppStore? store,
    bool? isFree,
  }) {
    return StoreApp(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      developerName: developerName ?? this.developerName,
      rating: rating ?? this.rating,
      iconUrl: iconUrl ?? this.iconUrl,
      url: url ?? this.url,
      store: store ?? this.store,
      isFree: isFree ?? this.isFree,
    );
  }

  /// Returns this app as a JSON-encodable map.
  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "category": category,
        "developerName": developerName,
        "rating": rating,
        "iconUrl": iconUrl,
        "url": url,
        "store": store.name,
        "isFree": isFree,
      };

  @override
  bool operator ==(Object other) =>
      other is StoreApp && other.store == store && other.id == id;

  @override
  int get hashCode => Object.hash(store, id);

  @override
  String toString() => jsonEncode(toJson());
}
