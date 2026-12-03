# Lab 12 notes

These answers explain the implementation. Observations requiring a live API or Android
Studio are marked **pending** rather than presented as experiments that were performed.

## 1. First request

- A fixed seed is intended to reproduce the same people for the same API version, page,
  result count and filters. Without a seed, independent requests generate new collections.
  Keep all those parameters stable while paging. A saved fixture makes tests independent
  of the service and its availability. Running the seeded/unseeded experiments is pending
  because this environment returned 403 for the API.
- `location.coordinates.latitude` is nested two levels deep. Coordinates such as
  `"-69.8246"` are numeric values encoded as strings. `login.uuid` identifies a person;
  the national `id.value` can be null and is not the favourites key.
- US postcodes are commonly JSON numbers; GB and NL postcodes contain letters and are
  strings. `postcode.toString()` normalizes both. The live 20-result experiment is pending.
- The gender parameter is supported by the API; whether the exact seeded female request
  respects the filter must be observed with `dart run bin/peek.dart --female` (pending).
- `info` has seed/results/page/version but no total. The list cannot show “20 of N” or infer
  an ultimate last page. Load more stays available and displays the number currently shown.

## 2. Models and API

- `"-69.8246" as double` throws a runtime type error. Use `double.parse` for a numeric
  string; the model also accepts a JSON number through `value.toString()` before parsing.
- Ignore unneeded password/hash fields to reduce accidental propagation, storage and
  coupling to unrelated API fields. This app stores no passwords or hashes.
- `PeopleApi` uses a 10-second timeout. HTTP status failures, API error bodies, timeout,
  client connectivity failures, malformed JSON and invalid JSON shapes become readable
  `ApiException`s. The Cubit translates these into states rather than throwing at widgets.

## 3. People Cubit

- Retry preserves the stored seed: it repeats the failed operation and keeps the same
  collection. Refresh generates and saves a new seed because the user asked for new people.
- Lab 11's catalogue list did not necessarily carry the complete details/reviews, and its
  API supported fetching a product by ID. Random User returns all requested person fields
  in each list entry and cannot look up that generated person by UUID later. Pass the
  existing `Person` to details instead of making another random request.
- Each new load advances a generation counter, so an old request cannot replace a newer
  result after a settings change. A loadingMore flag blocks double-taps for the same page.
  A failed extra page retains existing people and offers Load more again with an error.

## 4. Preferences

| Value | Store | Reason |
| --- | --- | --- |
| Theme | shared_preferences | Small bool, needed at startup; not a structured record. |
| Login token | Secure credential storage | Preferences have no encryption; this app needs no token. |
| 500 favourite people | SQLite | Structured records requiring lookup, search, ordering and updates. |
| Last seed | shared_preferences | Small string needed to reproduce the collection. |

- A typo in a preference key compiles because keys are ordinary strings. The getter reads
  a different/missing key, uses its default and appears to forget the setting. Constant keys
  keep reads, writes and reset consistent.
- Classic shared_preferences on Android normally writes an XML shared preferences file
  in the app's private `shared_prefs` directory (often `FlutterSharedPreferences.xml`).
  Keys may have the plugin's `flutter.` prefix, e.g. `flutter.dark_mode`. Device Explorer
  inspection of this particular installation is pending; file details vary by backend.
- Uninstall normally removes the application's private preferences and databases. Android
  backup/restore may restore data depending on device settings. No uninstall experiment
  was performed here. Closing/relaunching alone should keep settings and favourites.
- The app awaits preferences and seed initialization before its first frame. SettingsCubit
  awaits writes before emitting a completed change, and MaterialApp follows its theme.
  A successful setting change reloads page one with the saved seed and new filters/size.

## 5. SQLite

- Birthday uses ISO-8601 **TEXT**, round-tripped with `DateTime.parse`; age is INTEGER,
  latitude/longitude are REAL and national ID is nullable TEXT. The full API date is kept,
  while the details screen displays the calendar date. saved_at is epoch milliseconds.
- Inlining `O'Brien` into a quoted SQL string terminates the string at the apostrophe and
  causes a syntax error; crafted input can alter the query. `LIKE ?` with `whereArgs`
  makes the whole input data. The tests include both an apostrophe and SQL-looking input.
  LIKE wildcard characters `%` and `_` deliberately retain their normal search meaning.
- Editing CREATE TABLE does not alter an already existing database. A development-only
  fix is deleting/reinstalling the app, which loses its local data. The production fix is
  a version increment plus an onUpgrade migration preserving existing records. Version 1
  in the migration test contains all T16 fields; version 2 adds only `note TEXT`.
- A whole person is stored because the API cannot retrieve them again by UUID, and the
  favourite must render offline. Image URLs cannot supply pixels offline, so the image
  widget falls back to an icon; the text and personal note remain available.
- The inspection query is `SELECT nat, COUNT(*) FROM favourites GROUP BY nat`.
  An actual Android App Inspection result is **pending**. For the three illustrative
  fixture people, if each is saved once, the expected groups are DK:1, FR:1, GB:1.
  This is an example result, not an observed device result.
- Re-saving a UUID updates one row and retains its existing note. Database tests use
  explicit timestamps to make ordering deterministic, and test a file-backed reopen
  plus a real v1-to-v2 upgrade without uninstalling or deleting rows.

## Checkpoint answers

1. **HTTP → offline screen:** `PeopleApi` (`lib/data/people_api.dart`) receives an
   `http.Response`, decodes its String body into `Map<String, dynamic>`, then
   `PeoplePage.fromJson` and `Person.fromJson` (`lib/models/`) create typed objects.
   `PeopleCubit` emits `PeopleLoaded` and `PersonTile` draws a row. A star calls
   `FavouritesCubit.toggle`, which sends the Person to `FavouritesDb.add`;
   `Person.toMap` creates a `Map<String, Object?>` SQLite row. After a restart,
   `FavouritesDb.all` reads rows and `Person.fromMap` reconstructs the objects.
   `FavouritesLoaded` carries them and the UUID set to the favourites widgets.
   No network step is involved in restoring favourites.
2. **Three stores:** The network generates fresh people and does not accept favourites.
   Preferences keep a theme bool and seed string; they cannot query structured people.
   SQLite keeps complete favourites and notes, which need offline queries and updates.
   Fetching those settings remotely is unnecessary; encoding hundreds of contacts into
   preference keys would sacrifice database queries and schema management.
3. **Seed and page:** The seed selects a repeatable generated collection; page selects a
   segment with a fixed result count/filter set. Saving the seed allows restart and Retry
   to return to that collection. Refresh changes it intentionally.
4. **Creation and upgrades:** onCreate runs for a new database file. onUpgrade runs when
   an existing file's version is lower than the requested version. Reinstalling as a
   workaround can erase favourites, notes and settings; migration preserves them.
5. **Bound values and constant keys:** `?` arguments prevent apostrophe bugs and SQL
   injection by separating query structure from user data. Constant preference keys
   prevent mismatched strings that silently read defaults instead of saved settings.
