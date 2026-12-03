import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:people_book/main.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:people_book/models/person.dart';
import 'helpers.dart';

// UI tests use an in-memory repository; the separate DB tests exercise real SQL.
class MemoryFavourites implements FavouritesDb {
  final _people = <String, Person>{};
  @override
  Future<List<Person>> all() async => _people.values.toList().reversed.toList();
  @override
  Future<int> count() async => _people.length;
  @override
  Future<bool> isFavourite(String uuid) async => _people.containsKey(uuid);
  @override
  Future<void> add(Person person, {int? savedAt}) async { _people[person.uuid] = person; }
  @override
  Future<void> remove(String uuid) async { _people.remove(uuid); }
  @override
  Future<List<Person>> search(String text) async => (await all()).where((p) =>
    p.fullName.toLowerCase().contains(text.toLowerCase())).toList();
  @override
  Future<void> updateNote(String uuid, String note) async {
    _people[uuid] = Person.fromMap({..._people[uuid]!.toMap(), 'note': note});
  }
  @override
  Future<void> close() async {}
}
void main() {
  testWidgets('list, details, favourite note, search and persistent theme are wired', (tester) async {
    SharedPreferences.setMockInitialValues({'seed':'lab12'});
    final settings = SettingsStore(await SharedPreferences.getInstance());
    final api = PeopleApi(client: MockClient((_) async => http.Response(fixtureBody(), 200)));
    await tester.pumpWidget(PeopleBookApp(settings: settings, db: MemoryFavourites(), api: api));
    await tester.pumpAndSettle();
    expect(find.text('Amelia Clarke'), findsOneWidget);
    await tester.tap(find.text('Amelia Clarke')); await tester.pumpAndSettle();
    expect(find.text('Person details'), findsOneWidget);
    expect(find.text('amelia.clarke@example.com'), findsOneWidget);
    await tester.tap(find.byTooltip('Save favourite')); await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.text('Edit note').hitTestable(),
      find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit note')); await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Meet at the library');
    await tester.tap(find.text('Save')); await tester.pumpAndSettle();
    expect(find.text('Meet at the library'), findsOneWidget);
    await tester.pageBack(); await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Favourites')); await tester.pumpAndSettle();
    expect(find.text('Amelia Clarke'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'nobody'); await tester.pumpAndSettle();
    expect(find.text('No favourites here yet.'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search')); await tester.pumpAndSettle();
    expect(find.text('Amelia Clarke'), findsOneWidget);
    await tester.pageBack(); await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings')); await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile)); await tester.pumpAndSettle();
    expect(settings.darkMode, true);
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.dark);
    expect(tester.takeException(), isNull);
  });
}
