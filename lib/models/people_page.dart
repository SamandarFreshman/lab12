import 'person.dart';

class PeoplePage {
  PeoplePage({required List<Person> people, required this.seed, required this.page})
      : people = List.unmodifiable(people);
  final List<Person> people;
  final String seed;
  final int page;
  factory PeoplePage.fromJson(Map<String, dynamic> json) {
    final info = json['info'] as Map<String, dynamic>;
    return PeoplePage(
      people: (json['results'] as List).map((e) => Person.fromJson(e as Map<String, dynamic>)).toList(),
      seed: info['seed'] as String, page: info['page'] as int,
    );
  }
}
