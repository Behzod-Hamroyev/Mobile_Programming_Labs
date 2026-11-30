import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('an empty store gives the defaults and keeps the seed it creates', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore(await SharedPreferences.getInstance());

    expect(store.darkMode, isFalse);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);
    final seed = store.seed;
    expect(seed, isNotEmpty);
    expect(store.seed, seed);
  });

  test('saved values are read back by a new store', () async {
    SharedPreferences.setMockInitialValues({});
    final first = SettingsStore(await SharedPreferences.getInstance());
    await first.setPageSize(50);
    await first.setNationalities(['GB', 'FR']);
    await first.setDarkMode(true);

    final second = SettingsStore(await SharedPreferences.getInstance());
    expect(second.pageSize, 50);
    expect(second.nationalities, ['GB', 'FR']);
    expect(second.darkMode, isTrue);
  });
}
