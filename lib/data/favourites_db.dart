import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/person.dart';

class FavouritesDb {
  FavouritesDb(this._db);
  final Database _db;
  static Future<FavouritesDb> open({DatabaseFactory? factory, String? path}) async {
    final f = factory ?? databaseFactory;
    final db = await f.openDatabase(path ?? p.join(await f.getDatabasesPath(), 'people_book.db'),
      options: OpenDatabaseOptions(version: 2,
        onCreate: (db, version) => db.execute('''CREATE TABLE favourites (
          uuid TEXT PRIMARY KEY, first_name TEXT NOT NULL, last_name TEXT NOT NULL,
          email TEXT NOT NULL, phone TEXT NOT NULL, city TEXT NOT NULL, country TEXT NOT NULL,
          postcode TEXT NOT NULL, nat TEXT NOT NULL, age INTEGER NOT NULL,
          thumbnail TEXT NOT NULL, picture TEXT NOT NULL, birthday TEXT NOT NULL,
          latitude REAL NOT NULL, longitude REAL NOT NULL, id_value TEXT,
          saved_at INTEGER NOT NULL, note TEXT)'''),
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) { await db.execute('ALTER TABLE favourites ADD COLUMN note TEXT'); }
        },
      ));
    return FavouritesDb(db);
  }
  Future<void> add(Person person, {int? savedAt}) async {
    await _db.transaction((txn) async {
      // Preserve a previously written note when the person is re-saved from the API.
      final old = await txn.query('favourites', columns: ['note'], where: 'uuid = ?', whereArgs: [person.uuid]);
      await txn.insert('favourites', {...person.toMap(),
        'note': person.note ?? (old.isEmpty ? null : old.first['note']),
        'saved_at': savedAt ?? DateTime.now().millisecondsSinceEpoch},
        conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }
  Future<List<Person>> all() async => (await _db.query('favourites', orderBy: 'saved_at DESC, uuid ASC')).map(Person.fromMap).toList();
  Future<void> remove(String uuid) async { await _db.delete('favourites', where: 'uuid = ?', whereArgs: [uuid]); }
  Future<bool> isFavourite(String uuid) async => (await _db.query('favourites', columns: ['uuid'], where: 'uuid = ?', whereArgs: [uuid], limit: 1)).isNotEmpty;
  Future<int> count() async => Sqflite.firstIntValue(await _db.rawQuery('SELECT COUNT(*) FROM favourites')) ?? 0;
  Future<List<Person>> search(String text) async {
    final pattern = '%${text.trim()}%';
    return (await _db.query('favourites', where: 'first_name LIKE ? OR last_name LIKE ?',
      whereArgs: [pattern, pattern], orderBy: 'saved_at DESC, uuid ASC')).map(Person.fromMap).toList();
  }
  Future<void> updateNote(String uuid, String note) async {
    await _db.update('favourites', {'note': note}, where: 'uuid = ?', whereArgs: [uuid]);
  }
  Future<void> close() => _db.close();
}
