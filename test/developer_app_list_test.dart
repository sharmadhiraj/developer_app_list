import "dart:io";

import "package:developer_app_list/developer_app_list.dart";
import "package:http/http.dart" as http;
import "package:http/testing.dart";
import "package:test/test.dart";

String _fixture(String name) => File("test/fixtures/$name").readAsStringSync();

const Map<String, String> _utf8Headers = {
  "content-type": "text/plain; charset=utf-8",
};

DeveloperAppList _listerReturning(String body, {int status = 200}) {
  return DeveloperAppList(
    client: MockClient(
      (request) async => http.Response(body, status, headers: _utf8Headers),
    ),
  );
}

void main() {
  group("fromAppStore", () {
    test("returns apps and skips the developer record", () async {
      final DeveloperAppList lister =
          _listerReturning(_fixture("app_store_lookup.json"));

      final List<StoreApp> apps =
          await lister.fromAppStore("zipoapps/id1671444635");

      expect(apps, hasLength(2));
      expect(apps.first.store, AppStore.appStore);
      expect(apps.first.id, isNotEmpty);
      expect(apps.first.iconUrl, startsWith("https://"));
      expect(apps.last.isFree, isTrue);
    });

    test("sends developer id and default country", () async {
      late Uri requested;
      final DeveloperAppList lister = DeveloperAppList(
        client: MockClient((request) async {
          requested = request.url;
          return http.Response("{}", 200);
        }),
      );

      await lister.fromAppStore("id1671444635");

      expect(requested.queryParameters["id"], "1671444635");
      expect(requested.queryParameters["country"], "us");
      expect(requested.queryParameters["entity"], "software");
    });

    test("rejects an invalid developer id", () {
      expect(
        _listerReturning("{}").fromAppStore("not-an-id"),
        throwsA(isA<DeveloperAppListException>()),
      );
    });
  });

  group("fromPlayStore", () {
    test("returns apps", () async {
      final DeveloperAppList lister =
          _listerReturning(_fixture("play_developer.html"));

      final List<StoreApp> apps =
          await lister.fromPlayStore("7308236621174667518");

      expect(apps, hasLength(2));
      expect(apps.first.id, "np.com.dhirajsharma.work_hours_tracker");
      expect(apps.first.name, "Work Hours Tracker: Pay & Tips");
      expect(apps.first.category, "Business");
      expect(apps.first.store, AppStore.playStore);
      expect(
        apps.first.url,
        "https://play.google.com/store/apps/details?id=np.com.dhirajsharma.work_hours_tracker",
      );
    });

    test("accepts a developer URL", () async {
      late Uri requested;
      final DeveloperAppList lister = DeveloperAppList(
        client: MockClient((request) async {
          requested = request.url;
          return http.Response(
            _fixture("play_developer.html"),
            200,
            headers: _utf8Headers,
          );
        }),
      );

      await lister.fromPlayStore(
        "https://play.google.com/store/apps/dev?id=7308236621174667518",
      );

      expect(requested.path, "/store/apps/dev");
      expect(requested.queryParameters["id"], "7308236621174667518");
      expect(requested.queryParameters["hl"], "en");
    });

    test("reads the wrapped layout used by developer names", () async {
      const String html =
          "<script>AF_initDataCallback({key: 'ds:3', hash: '1', "
          "data:[[null,[[null,null,[[[[[\"pkg.one\",7],null,null,\"App One\"]]]]]]]], "
          "sideChannel: {}});</script>";

      final List<StoreApp> apps =
          await _listerReturning(html).fromPlayStore("X");

      expect(apps.single.id, "pkg.one");
    });

    test("throws when the page has no apps", () {
      expect(
        _listerReturning("<html></html>").fromPlayStore("1"),
        throwsA(isA<DeveloperAppListException>()),
      );
    });

    test("throws on a failing status", () {
      expect(
        _listerReturning("", status: 500).fromPlayStore("1"),
        throwsA(isA<DeveloperAppListException>()),
      );
    });
  });

  group("detailsOf", () {
    test("reads App Store details", () async {
      final DeveloperAppList lister =
          _listerReturning(_fixture("app_store_lookup.json"));
      final StoreApp app = (await lister.fromAppStore("1671444635")).first;

      final AppDetails details = await lister.detailsOf(app);

      expect(details.app, app);
      expect(details.description, isNotEmpty);
      expect(details.version, isNotNull);
      expect(details.releaseDate, isNotNull);
      expect(details.screenshotUrls, isNotEmpty);
      expect(details.installs, isNull);
    });

    test("reads Play Store details", () async {
      final DeveloperAppList lister =
          _listerReturning(_fixture("play_details.html"));
      const StoreApp app = StoreApp(
        id: "com.mojang.minecraftpe",
        name: "Minecraft",
        category: "Arcade",
        developerName: "Mojang",
        rating: 4.3,
        iconUrl: "",
        url: "",
        store: AppStore.playStore,
        isFree: false,
      );

      final AppDetails details = await lister.detailsOf(app);

      expect(details.description, startsWith("Dive into an open world"));
      expect(details.installs, "100,000,000+");
      expect(details.ratingCount, 5895889);
      expect(details.price, 6.99);
      expect(details.currency, "USD");
      expect(details.updatedDate, isNotNull);
      expect(details.screenshotUrls, isNotEmpty);
      expect(details.version, "1.26.66.1");
      expect(details.minimumOsVersion, "8.0");
      expect(details.releaseNotes, contains("Various bug fixes"));
      expect(details.releaseDate!.year, 2011);
      expect(details.updatedDate!.year, 2026);
    });

    test("throws when the app is not on the page", () {
      const StoreApp app = StoreApp(
        id: "other.app",
        name: "Other",
        category: "",
        developerName: "",
        rating: 0,
        iconUrl: "",
        url: "",
        store: AppStore.playStore,
        isFree: true,
      );

      expect(
        _listerReturning(_fixture("play_details.html")).detailsOf(app),
        throwsA(isA<DeveloperAppListException>()),
      );
    });
  });

  group("fromBothStores", () {
    test("combines both lists", () async {
      final DeveloperAppList lister = DeveloperAppList(
        client: MockClient((request) async {
          final String fixture = request.url.host == "itunes.apple.com"
              ? "app_store_lookup.json"
              : "play_developer.html";
          return http.Response(_fixture(fixture), 200, headers: _utf8Headers);
        }),
      );

      final List<StoreApp> apps = await lister.fromBothStores(
        playStoreDeveloper: "7308236621174667518",
        appStoreDeveloper: "1671444635",
      );

      expect(apps.map((app) => app.store).toSet(), AppStore.values.toSet());
      expect(apps, hasLength(4));
    });
  });
}
