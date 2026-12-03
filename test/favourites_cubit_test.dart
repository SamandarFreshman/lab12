import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/cubit/favourites_cubit.dart';
import 'helpers.dart';

void main() {
  sqfliteFfiInit();
  late FavouritesDb db;
  late FavouritesCubit cubit;
  setUp(() async {
    db = await FavouritesDb.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    cubit = FavouritesCubit(db);
  });
  tearDown(() async { await cubit.close(); await db.close(); });
  test('rapid toggles serialize and favourite IDs remain global during search', () async {
    final people = fixturePage().people;
    await cubit.load();
    await cubit.toggle(people[0]);
    await cubit.toggle(people[1]);
    await cubit.search(people[0].firstName);
    final state = cubit.state as FavouritesLoaded;
    expect(state.people, hasLength(1));
    expect(state.total, 2);
    expect(state.uuids, contains(people[1].uuid));
    await cubit.updateNote(people[1].uuid, 'Hidden by search');
    expect((cubit.state as FavouritesLoaded).notes[people[1].uuid], 'Hidden by search');
    final first = cubit.toggle(people[0]);
    final second = cubit.toggle(people[0]);
    await Future.wait([first, second]);
    expect(await db.isFavourite(people[0].uuid), true);
  });
}
