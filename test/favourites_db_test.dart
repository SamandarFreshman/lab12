import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'helpers.dart';

void main() {
  sqfliteFfiInit();
  late FavouritesDb db;
  setUp(() async { db = await FavouritesDb.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath); });
  tearDown(() => db.close());
  test('newest first and duplicate saves keep two rows', () async {
    final people = fixturePage().people;
    await db.add(people[0], savedAt: 100);
    await db.add(people[1], savedAt: 200);
    expect((await db.all()).map((p) => p.uuid), [people[1].uuid, people[0].uuid]);
    await db.add(people[0], savedAt: 300);
    expect(await db.count(), 2);
    expect((await db.all()).first.uuid, people[0].uuid);
  });
  test('removed person is no longer a favourite', () async {
    final person = fixturePage().people.first;
    await db.add(person);
    expect(await db.isFavourite(person.uuid), true);
    await db.remove(person.uuid);
    expect(await db.isFavourite(person.uuid), false);
    expect(await db.count(), 0);
  });
  test('parameterized names and notes support apostrophes and SQL-looking input', () async {
    final row = fixturePage().people.first.toMap();
    row['last_name'] = "O'Brien";
    final person = Person.fromMap(row);
    await db.add(person);
    expect(await db.search("O'Brien"), hasLength(1));
    expect(await db.search("' OR 1=1 --"), isEmpty);
    await db.updateNote(person.uuid, "O'Brien's friend");
    await db.add(person);
    expect((await db.all()).first.note, "O'Brien's friend");
    expect((await db.all()).first.toMap()['birthday'], row['birthday']);
  });
  test('file-backed favourites and notes survive closing and reopening', () async {
    final dir = await Directory.systemTemp.createTemp('people-book-restart');
    final path = '${dir.path}/people.db';
    final person = fixturePage().people.first;
    var persistent = await FavouritesDb.open(factory: databaseFactoryFfi, path: path);
    try {
      await persistent.add(person);
      await persistent.updateNote(person.uuid, 'Offline note');
      await persistent.close();
      persistent = await FavouritesDb.open(factory: databaseFactoryFfi, path: path);
      expect((await persistent.all()).single.note, 'Offline note');
      expect(await persistent.isFavourite(person.uuid), true);
    } finally { await persistent.close(); await dir.delete(recursive: true); }
  });
  test('real v1 file upgrades to v2 without losing rows', () async {
    final dir = await Directory.systemTemp.createTemp('people-book-migration');
    final path = '${dir.path}/people.db';
    final person = fixturePage().people.first;
    final old = await databaseFactoryFfi.openDatabase(path, options: OpenDatabaseOptions(version: 1,
      onCreate: (db, version) => db.execute('''CREATE TABLE favourites (
        uuid TEXT PRIMARY KEY, first_name TEXT NOT NULL, last_name TEXT NOT NULL,
        email TEXT NOT NULL, phone TEXT NOT NULL, city TEXT NOT NULL, country TEXT NOT NULL,
        postcode TEXT NOT NULL, nat TEXT NOT NULL, age INTEGER NOT NULL,
        thumbnail TEXT NOT NULL, picture TEXT NOT NULL, birthday TEXT NOT NULL,
        latitude REAL NOT NULL, longitude REAL NOT NULL, id_value TEXT, saved_at INTEGER NOT NULL)''')));
    final row = person.toMap()..remove('note');
    await old.insert('favourites', {...row, 'saved_at': 100});
    await old.close();
    final migrated = await FavouritesDb.open(factory: databaseFactoryFfi, path: path);
    try {
      expect((await migrated.all()).single.uuid, person.uuid);
      expect((await migrated.all()).single.note, isNull);
      await migrated.updateNote(person.uuid, 'Migrated successfully');
      expect((await migrated.all()).single.note, 'Migrated successfully');
    } finally { await migrated.close(); await dir.delete(recursive: true); }
  });
}
