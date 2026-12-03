import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:people_book/data/settings_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() { SharedPreferences.setMockInitialValues({}); });
  test('empty store gives defaults and saves a generated seed', () async {
    final store = SettingsStore(await SharedPreferences.getInstance());
    expect(store.darkMode, false);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);
    final seed = await store.getSeed();
    expect(seed, isNotEmpty);
    expect(await store.getSeed(), seed);
  });
  test('second store reads persisted settings', () async {
    final first = SettingsStore(await SharedPreferences.getInstance());
    await first.setPageSize(50);
    await first.setNationalities(['us', 'gb']);
    await first.setDarkMode(true);
    await first.setSeed('repeatable');
    final second = SettingsStore(await SharedPreferences.getInstance());
    expect(second.pageSize, 50);
    expect(second.nationalities, ['us', 'gb']);
    expect(second.darkMode, true);
    expect(await second.getSeed(), 'repeatable');
  });
  test('reset removes only the four application keys', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('unrelated', 'keep');
    final store = SettingsStore(prefs);
    await store.setPageSize(10);
    await store.setDarkMode(true);
    await store.setSeed('old');
    await store.setNationalities(['nl']);
    await store.reset();
    expect(store.pageSize, 20);
    expect(store.darkMode, false);
    expect(store.nationalities, isEmpty);
    expect(prefs.getString('seed'), isNull);
    expect(prefs.getString('unrelated'), 'keep');
  });
}
