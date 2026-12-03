import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:people_book/cubit/settings_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('cubit writes before publishing settings and resets defaults', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore(await SharedPreferences.getInstance());
    final cubit = SettingsCubit(store);
    addTearDown(cubit.close);
    await cubit.setDarkMode(true);
    await cubit.setPageSize(50);
    await cubit.setNationalities(['nl']);
    expect(store.darkMode, true);
    expect(cubit.state.pageSize, 50);
    expect(cubit.state.nationalities, ['nl']);
    await cubit.reset();
    expect(cubit.state.darkMode, false);
    expect(cubit.state.pageSize, 20);
    expect(cubit.state.nationalities, isEmpty);
    expect(cubit.state.saving, false);
  });
}
