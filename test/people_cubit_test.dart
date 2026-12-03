import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/data/settings_store.dart';
import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SettingsStore store;
  setUp(() async {
    SharedPreferences.setMockInitialValues({'seed':'lab12','page_size':10,'nationalities':['gb']});
    store = SettingsStore(await SharedPreferences.getInstance());
  });
  blocTest<PeopleCubit, PeopleState>('load emits loading then people',
    build: () {
      final api = PeopleApi(client: MockClient((request) async {
        expect(request.url.queryParameters['results'], '10');
        expect(request.url.queryParameters['nat'], 'gb');
        return http.Response(fixtureBody(), 200);
      }));
      addTearDown(api.close);
      return PeopleCubit(api, store);
    }, act: (cubit) => cubit.load(),
    expect: () => [isA<PeopleLoading>(), isA<PeopleLoaded>().having((s) => s.people.length, 'count', 3)]);
  test('loadMore prevents concurrent duplicate requests and keeps data on failure', () async {
    var requests = 0;
    final requestStarted = Completer<void>();
    final pending = Completer<http.Response>();
    final api = PeopleApi(client: MockClient((request) async {
      requests++;
      if (requests == 1) return http.Response(fixtureBody(), 200);
      expect(request.url.queryParameters['page'], '2');
      expect(request.url.queryParameters['seed'], 'lab12');
      requestStarted.complete();
      return pending.future;
    }));
    final cubit = PeopleCubit(api, store);
    addTearDown(api.close); addTearDown(cubit.close);
    await cubit.load();
    final more = cubit.loadMore();
    await requestStarted.future;
    await cubit.loadMore();
    expect(requests, 2);
    pending.complete(http.Response('failed', 500));
    await more;
    final state = cubit.state as PeopleLoaded;
    expect(state.page, 1); expect(state.people, hasLength(3));
    expect(state.loadingMore, false); expect(state.error, isNotNull);
  });
  test('refresh saves a new seed; retry uses it again', () async {
    final seeds = <String>[];
    final api = PeopleApi(client: MockClient((request) async {
      final seed = request.url.queryParameters['seed']!;
      seeds.add(seed);
      return http.Response(fixtureBody(seed: seed), 200);
    }));
    final cubit = PeopleCubit(api, store);
    addTearDown(api.close); addTearDown(cubit.close);
    await cubit.load(); await cubit.refresh(); await cubit.load();
    expect(seeds[0], 'lab12'); expect(seeds[1], isNot('lab12'));
    expect(seeds[2], seeds[1]); expect(await store.getSeed(), seeds[1]);
  });
  test('old loadMore cannot overwrite a settings reload', () async {
    final pending = Completer<http.Response>();
    final api = PeopleApi(client: MockClient((request) async {
      if (request.url.queryParameters['page'] == '2') return pending.future;
      return http.Response(fixtureBody(seed: request.url.queryParameters['seed']!), 200);
    }));
    final cubit = PeopleCubit(api, store);
    addTearDown(api.close); addTearDown(cubit.close);
    await cubit.load();
    final more = cubit.loadMore();
    await cubit.load(seed: 'new');
    pending.complete(http.Response(fixtureBody(page: 2), 200));
    await more;
    expect((cubit.state as PeopleLoaded).seed, 'new');
    expect((cubit.state as PeopleLoaded).page, 1);
  });
}
