import 'dart:convert';
import 'dart:io';
import 'package:people_book/models/people_page.dart';

Map<String, dynamic> fixtureJson() => jsonDecode(File('test/fixtures/people.json').readAsStringSync()) as Map<String, dynamic>;
PeoplePage fixturePage() => PeoplePage.fromJson(fixtureJson());
String fixtureBody({int page = 1, String seed = 'lab12'}) {
  final json = fixtureJson();
  (json['info'] as Map<String, dynamic>)['page'] = page;
  (json['info'] as Map<String, dynamic>)['seed'] = seed;
  return jsonEncode(json);
}
