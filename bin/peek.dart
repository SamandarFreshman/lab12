// ignore_for_file: avoid_print
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<void> main(List<String> args) async {
  final query = {'results': args.contains('--postcodes') ? '20' : '3',
    if (!args.contains('--unseeded')) 'seed': 'lab12',
    if (args.contains('--postcodes')) 'nat': 'us,gb,nl',
    if (args.contains('--female')) 'gender': 'female'};
  final response = await http.get(Uri.https('randomuser.me', '/api/1.4/', query)).timeout(const Duration(seconds: 10));
  print(response.statusCode);
  final json = jsonDecode(response.body) as Map<String, dynamic>;
  final people = json['results'] as List;
  print(people.length);
  for (final p in people) {
    print('${p['name']['first']}: ${p['location']['postcode'].runtimeType}, ${p['gender']}');
  }
  print(json['info']);
}
