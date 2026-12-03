import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/people_page.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class PeopleApi {
  PeopleApi({http.Client? client, this.timeout = const Duration(seconds: 10)})
      : _client = client ?? http.Client();
  final http.Client _client;
  final Duration timeout;
  Future<PeoplePage> getPeople({required String seed, int page = 1,
      int results = 20, List<String> nats = const []}) async {
    final uri = Uri.https('randomuser.me', '/api/1.4/', {
      'seed': seed, 'page': '$page', 'results': '$results',
      'inc': 'name,location,email,login,dob,phone,id,picture,nat',
      if (nats.isNotEmpty) 'nat': nats.join(','),
    });
    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) {
        throw ApiException('The server answered ${response.statusCode}. Please try again.');
      }
      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      if (json['error'] case final String message) { throw ApiException(message); }
      return PeoplePage.fromJson(json);
    } on TimeoutException {
      throw const ApiException('The request took too long. Please try again.');
    } on http.ClientException {
      throw const ApiException('Cannot connect. Check your internet connection.');
    } on FormatException {
      throw const ApiException('The server sent unreadable data. Please try again.');
    } on TypeError {
      throw const ApiException('The server sent unexpected data. Please try again.');
    }
  }
  void close() => _client.close();
}
