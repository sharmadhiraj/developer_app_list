// ignore_for_file: avoid_print
import "package:developer_app_list/developer_app_list.dart";

Future<void> main() async {
  final DeveloperAppList lister = DeveloperAppList();

  final List<StoreApp> playApps =
      await lister.fromPlayStore("7308236621174667518");
  final List<StoreApp> iosApps = await lister.fromAppStore("1671444635");
  for (final StoreApp app in [...playApps, ...iosApps]) {
    print("${app.store.name}: ${app.name} (${app.rating})");
  }

  final AppDetails details = await lister.detailsOf(iosApps.first);
  print(details.description);

  lister.close();
}
