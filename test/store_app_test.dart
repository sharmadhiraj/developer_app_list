import "package:developer_app_list/developer_app_list.dart";
import "package:test/test.dart";

void main() {
  const StoreApp app = StoreApp(
    id: "a.b.c",
    name: "App",
    category: "Tools",
    developerName: "Dev",
    rating: 4.5,
    iconUrl: "https://icon",
    url: "https://url",
    store: AppStore.playStore,
    isFree: true,
  );

  test("equality uses store and id", () {
    expect(app, app.copyWith(name: "Renamed"));
    expect(app == app.copyWith(store: AppStore.appStore), isFalse);
    expect(app.hashCode, app.copyWith(rating: 1).hashCode);
  });

  test("copyWith replaces only given fields", () {
    final StoreApp copy = app.copyWith(name: "New");

    expect(copy.name, "New");
    expect(copy.category, "Tools");
  });

  test("toJson uses the store name", () {
    expect(app.toJson()["store"], "playStore");
    expect(app.toJson()["isFree"], true);
  });
}
