# Submission and demonstration

Implemented: four screens, handwritten models, API service, three Cubits, preferences,
SQLite favourites CRUD/search/count, notes, v2 migration and offline test source.

Before submitting:

1. Enable the saved network-domain changes in cloud environment settings and publish.
2. Run `flutter pub get`, `flutter analyze`, `flutter test` and `flutter build apk --debug`.
   Resolve any failures; these commands have not run successfully in this instance.
3. Capture a real API response and perform the live experiments listed in NOTES.md.
4. Run on an Android device/emulator. Verify the same theme and people after fully
   closing/relaunching, and favourites/notes after a restart in airplane mode.
5. Check the preferences file and run the nationality grouping query in Android Studio.
6. Record a genuine demonstration under 60 seconds:
   - 0–10 s: list, Load more, pull to refresh;
   - 10–20 s: change page size/theme, open details, star two people;
   - 20–35 s: fully close/reopen, turn on airplane mode;
   - 35–55 s: open favourites, search, add/reopen a note, swipe-delete one favourite.
7. Review, commit and push to the lab repository. The lab asks for milestone tags
   `p1-setup`, `p2-api`, `p3-cubit`, `p4-prefs`, `p5-sqlite`; none have been manufactured
   as historical checkpoints here. No push or recording has been performed.

A saved configuration draft is not a published environment, and test source is not
proof of passing tests. The current blocker is the cloud network's 403 response to
Flutter SDK downloads, not a completed compiler/test diagnosis of the application.
