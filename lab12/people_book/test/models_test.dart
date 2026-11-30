import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('the fixture gives three people with string postcodes and double coordinates', () {
    final json = jsonDecode(File('test/fixtures/people.json').readAsStringSync());
    final page = PeoplePage.fromJson(json as Map<String, dynamic>);

    expect(page.people, hasLength(3));
    expect(page.seed, 'lab12');
    expect(page.page, 1);
    final first = page.people.first;
    expect(first.fullName, 'Douglas Cruz');
    expect(first.postcode, isA<String>());
    expect(first.latitude, 87.3217);
    expect(first.longitude, -113.9607);
    expect(page.people.last.idValue, isNull);
  });

  test('a numeric postcode and a null id value do not crash', () {
    final person = Person.fromJson({
      'name': {'first': 'Ada', 'last': 'Byron'},
      'location': {
        'city': 'London',
        'country': 'United Kingdom',
        'postcode': 12345,
        'coordinates': {'latitude': '51.5072', 'longitude': '-0.1276'},
      },
      'email': 'ada@example.com',
      'login': {'uuid': 'u-1'},
      'dob': {'date': '1815-12-10T08:00:00.000Z', 'age': 36},
      'phone': '0123',
      'id': {'name': '', 'value': null},
      'picture': {'large': 'l.jpg', 'thumbnail': 't.jpg'},
      'nat': 'GB',
    });

    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.birthday.year, 1815);
    expect(person.latitude, 51.5072);
  });
}
