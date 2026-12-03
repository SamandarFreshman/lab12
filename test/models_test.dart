import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/person.dart';
import 'helpers.dart';

void main() {
  test('three people parse with String postcodes and double coordinates', () {
    final page = fixturePage();
    expect(page.people, hasLength(3));
    expect(page.seed, 'lab12');
    expect(page.page, 1);
    expect(page.people.first.fullName, 'Amelia Clarke');
    for (final person in page.people) {
      expect(person.postcode, isA<String>());
      expect(person.latitude, isA<double>());
      expect(person.longitude, 42.1234);
      expect(person.birthday.year, 1996);
    }
  });
  test('numeric postcode and null national ID are safe', () {
    final json = (fixtureJson()['results'] as List).first as Map<String, dynamic>;
    (json['location'] as Map<String, dynamic>)['postcode'] = 12345;
    (json['id'] as Map<String, dynamic>)['value'] = null;
    final person = Person.fromJson(json);
    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(Person.fromMap(person.toMap()).toMap(), person.toMap());
  });
}
