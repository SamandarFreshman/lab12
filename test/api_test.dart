import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';
import 'helpers.dart';

void main() {
  test('200 error body becomes ApiException', () async {
    final api = PeopleApi(client: MockClient((_) async => http.Response('{"error":"down"}', 200)));
    addTearDown(api.close);
    await expectLater(api.getPeople(seed: 'lab12'), throwsA(isA<ApiException>().having((e) => e.message, 'message', 'down')));
  });
  test('request pins version and includes seed, page, size, filters and required fields', () async {
    final api = PeopleApi(client: MockClient((request) async {
      expect(request.url.path, '/api/1.4/');
      expect(request.url.queryParameters, containsPair('seed', 'saved'));
      expect(request.url.queryParameters, containsPair('page', '2'));
      expect(request.url.queryParameters, containsPair('results', '50'));
      expect(request.url.queryParameters, containsPair('nat', 'us,gb'));
      expect(request.url.queryParameters['inc'], contains('login'));
      return http.Response(fixtureBody(page: 2), 200);
    }));
    addTearDown(api.close);
    expect((await api.getPeople(seed: 'saved', page: 2, results: 50, nats: ['us', 'gb'])).page, 2);
  });
  for (final code in [403, 500]) {
    test('HTTP $code becomes a readable error', () async {
      final api = PeopleApi(client: MockClient((_) async => http.Response('failure', code)));
      addTearDown(api.close);
      await expectLater(api.getPeople(seed: 'x'), throwsA(isA<ApiException>()));
    });
  }
  test('invalid JSON and invalid shape become ApiException', () async {
    for (final body in ['not JSON', '{"results":null,"info":{}}']) {
      final api = PeopleApi(client: MockClient((_) async => http.Response(body, 200)));
      addTearDown(api.close);
      await expectLater(api.getPeople(seed: 'x'), throwsA(isA<ApiException>()));
    }
  });
  test('network failure becomes ApiException', () async {
    final api = PeopleApi(client: MockClient((_) async => throw http.ClientException('offline')));
    addTearDown(api.close);
    await expectLater(api.getPeople(seed: 'x'), throwsA(isA<ApiException>()));
  });
  test('timeout becomes ApiException', () async {
    final response = Completer<http.Response>();
    final api = PeopleApi(client: MockClient((_) => response.future), timeout: const Duration(milliseconds: 5));
    addTearDown(api.close);
    await expectLater(api.getPeople(seed: 'x'), throwsA(isA<ApiException>().having((e) => e.message, 'message', contains('too long'))));
    response.complete(http.Response(fixtureBody(), 200));
  });
}
