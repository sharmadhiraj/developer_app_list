# Developer App List

[![pub package](https://img.shields.io/pub/v/developer_app_list.svg)](https://pub.dev/packages/developer_app_list)
[![CI](https://github.com/sharmadhiraj/developer_app_list/actions/workflows/ci.yml/badge.svg)](https://github.com/sharmadhiraj/developer_app_list/actions/workflows/ci.yml)

List a developer's apps on Google Play and the App Store, and get the full details of any app.
Pure Dart, no API keys.

```
final apps = DeveloperAppList();

final playApps = await apps.fromPlayStore("7308236621174667518");
final iosApps = await apps.fromAppStore("1671444635");

final details = await apps.detailsOf(iosApps.first);
print(details.description);
```

## Find the developer ID

Paste the ID, or the whole developer URL.

| Store       | Developer URL                                           | ID                                |
|-------------|---------------------------------------------------------|-----------------------------------|
| Google Play | `play.google.com/store/apps/dev?id=7308236621174667518` | `7308236621174667518` or the name |
| App Store   | `apps.apple.com/us/developer/zipoapps/id1671444635`     | `1671444635`                      |

## API

| Method                                                    | Returns          | Notes                             |
|-----------------------------------------------------------|------------------|-----------------------------------|
| `fromPlayStore(developer)`                                | `List<StoreApp>` | Numeric ID, name, or URL.         |
| `fromAppStore(developer)`                                 | `List<StoreApp>` | Numeric ID or URL.                |
| `fromBothStores(playStoreDeveloper:, appStoreDeveloper:)` | `List<StoreApp>` | Google Play first.                |
| `detailsOf(app)`                                          | `AppDetails`     | Works for apps from either store. |

`DeveloperAppList(country: "us", language: "en", client: ...)`: all optional. `country` picks the
storefront (availability and prices), `language` is used by Google Play.

Errors are thrown as `DeveloperAppListException`.

## StoreApp

`id`, `name`, `category`, `developerName`, `rating`, `iconUrl`, `url`, `store`
(`AppStore.playStore` or `AppStore.appStore`), `isFree`.

## AppDetails

`app`, `description`, `releaseNotes`, `version`, `releaseDate`, `updatedDate`, `ratingCount`,
`price`, `currency`, `screenshotUrls`, `minimumOsVersion`, `contentRating`, plus:

| Field           | Google Play | App Store |
|-----------------|:-----------:|:---------:|
| `installs`      |     yes     |           |
| `fileSizeBytes` |             |    yes    |

Fields a store does not publish are `null`.

## How it works

The App Store uses Apple's
official [iTunes Lookup API](https://performance-partners.apple.com/search-api).
Google Play has no public API for this, so its store pages are read, and a layout change on Google's
side can break it. Please [open an issue](https://github.com/sharmadhiraj/developer_app_list/issues)
if it does.

## Contributing

`dart test` runs offline tests. `dart test -t live --run-skipped` checks the real stores.
