@Tags(["live"])
library;

import "package:developer_app_list/developer_app_list.dart";
import "package:test/test.dart";

void main() {
  final DeveloperAppList lister = DeveloperAppList();
  tearDownAll(lister.close);

  test("lists and details App Store apps", () async {
    final List<StoreApp> apps = await lister.fromAppStore("1671444635");
    final AppDetails details = await lister.detailsOf(apps.first);

    expect(apps, isNotEmpty);
    expect(details.description, isNotEmpty);
  });

  test("lists and details Play Store apps by numeric ID", () async {
    final List<StoreApp> apps =
        await lister.fromPlayStore("7308236621174667518");
    final AppDetails details = await lister.detailsOf(apps.first);

    expect(apps, isNotEmpty);
    expect(details.description, isNotEmpty);
  });

  test("lists Play Store apps by developer name", () async {
    final List<StoreApp> apps = await lister.fromPlayStore("Google LLC");

    expect(apps, isNotEmpty);
  });
}
