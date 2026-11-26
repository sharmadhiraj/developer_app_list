## 2.0.0

### Breaking changes

* Replaced the static `DeveloperAppList.getAndroidApps` and `getIosApps` with an instance:
  `fromPlayStore` and `fromAppStore`.
* `App` is now `StoreApp`, `AppPlatform` is now `AppStore` (`playStore`, `appStore`), and
  `imageUrl` is now `iconUrl`.
* iOS `StoreApp.id` is now the numeric App Store ID (it was the bundle ID).
* Failures throw `DeveloperAppListException` instead of printing and returning an empty list.
* Removed the `flutter` SDK dependency (the package is pure Dart). Imports now come from
  `package:developer_app_list/developer_app_list.dart` only.

### Added

* `detailsOf(app)` returns `AppDetails` (description, release notes, version, dates, rating count,
  price, screenshots, minimum OS, content rating, installs, file size) for either store.
* `fromBothStores` for one combined list.
* Developer IDs can be pasted as URLs, and Google Play developers by name.
* `country` and `language` options (default `us` and `en`) and an injectable `http.Client`.
* `StoreApp.copyWith`, `toJson`, `==` and `hashCode`.
* Unit tests with fixtures, an opt-in live test and a CI workflow.

### Changed

* The App Store now uses Apple's official iTunes Lookup API instead of scraping HTML, which also
  returns every app instead of one page.
* The Google Play parser locates the app list by structure instead of fixed positions.

## 1.0.0

* Internal improvements.
* Added `platform` (Android/iOS) and `isFree` fields to the `App` model.

## 0.0.2

* Fix issue with Android

## 0.0.1

* Implement basic functionality.
