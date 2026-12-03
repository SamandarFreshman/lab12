# People Book — Lab 12

Flutter contacts app following `Lab_12_Random_Users_SharedPreferences_SQLite.pdf`.

- People list: Random User API v1.4, repeatable seed, paging, retry, pull-to-refresh.
- Details: picture, contact information, birthday, coordinates, ID and favourite note.
- Favourites: full local SQLite records, newest first, search, count, stars and swipe deletion.
- Settings: theme, 10/20/50 people per page and nationality filters in shared_preferences.
- SQLite version 2 adds notes to version 1 without discarding saved people.

Widgets send actions to Cubits; only the data layer touches HTTP, preferences or SQL.
Models are handwritten. All SQL values use bound parameters.

## Run

Use Flutter stable with Dart 3.8 or newer. Android requires a configured Android SDK, Java 17, and an Android 7.0 (API 24) or newer device.

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d <android-device-id>
```

An Android project with INTERNET permission and a checksum-pinned Gradle wrapper is included.
Linux scaffolding is also included; Linux requires clang, cmake, ninja-build, pkg-config,
libgtk-3-dev, libstdc++-12-dev and SQLite. Run `flutter run -d linux` on a prepared desktop.
Linux uses sqflite_common_ffi; Android uses sqflite. Web is not configured.

No API keys are required. Network access is needed for randomuser.me and for SDK/package
downloads (including storage.googleapis.com, pub.dev, and their artifact hosts).
Existing favourites and notes need no internet; pictures fall back to a person icon offline.

## Tests and data

The tests cover models, request parameters, server/network/timeout/malformed-data failures,
paging concurrency, settings, SQLite sorting/upserts/search/delete, file reopen persistence,
and a real version 1 → 2 migration. Widget tests cover navigation, notes, search and theme.
Tests use injected clients and local stores; they do not call the network.

**Fixture provenance:** `test/fixtures/people.json` is a handwritten representative fixture,
not a captured API response. The cloud blocked the API during implementation. To complete
T3 exactly, capture a real response after enabling access:

```sh
curl --fail 'https://randomuser.me/api/1.4/?results=3&seed=lab12' -o /tmp/people-live.json
```

Keep the deterministic unit fixture unless also updating the assertions that name its people;
commit the live capture separately as `test/fixtures/people-live.json` and add a parsing test.
`dart run bin/peek.dart` supports `--unseeded`, `--postcodes`, and `--female` for the lab experiments.

## Validation status in this cloud instance

Flutter SDK bootstrap was blocked by HTTP CONNECT 403 for storage.googleapis.com.
The live API request was also blocked (403). Consequently `flutter pub get`, analysis,
Flutter tests, app startup and an APK build have **not** been verified. No lockfile is
claimed or generated without a successful dependency resolution. The checked-in tests
are intended checks, not a claim that they passed. Android XML parsing, relative import
resolution, the Gradle shell script syntax and official wrapper JAR checksum passed.
The actual CREATE TABLE and v1-to-v2 ALTER SQL statements were also executed successfully
with the host SQLite library; this is not a substitute for running the Dart database tests.

The two domains were saved in the environment configuration draft; that draft must be
reviewed/saved in environment settings and published before retrying setup here.

See [NOTES.md](NOTES.md) for answers and [SUBMISSION.md](SUBMISSION.md) for remaining
runtime demonstrations. No recording, Git tags, commits or push are claimed.
