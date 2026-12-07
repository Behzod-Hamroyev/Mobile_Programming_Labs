import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late FavouritesDb db;
  final people = PeoplePage.fromJson(
    jsonDecode(File('test/fixtures/people.json').readAsStringSync())
        as Map<String, dynamic>,
  ).people;
  final Person douglas = people[0];
  final Person ibralina = people[1];

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  test(
    'newest first, and saving the same person again does not duplicate',
    () async {
      await db.add(douglas, savedAt: DateTime(2026, 11, 30, 9));
      await db.add(ibralina, savedAt: DateTime(2026, 11, 30, 10));

      final all = await db.all();
      expect(all.map((p) => p.firstName), ['Ibralina', 'Douglas']);
      expect(all.last.latitude, douglas.latitude);
      expect(all.last.birthday, douglas.birthday);

      await db.add(douglas, savedAt: DateTime(2026, 11, 30, 11));
      expect(await db.count(), 2);
    },
  );

  test('a removed person is no longer a favourite', () async {
    await db.add(douglas);
    expect(await db.isFavourite(douglas.uuid), isTrue);

    await db.remove(douglas.uuid);
    expect(await db.isFavourite(douglas.uuid), isFalse);
    expect(await db.count(), 0);
  });

  test('a note is saved and cleared for one person only', () async {
    await db.add(douglas);
    await db.add(ibralina);
    await db.updateNote(douglas.uuid, "Met at O'Hare");
    var saved = await db.all();
    expect(
      saved.firstWhere((p) => p.uuid == douglas.uuid).note,
      "Met at O'Hare",
    );
    expect(saved.firstWhere((p) => p.uuid == ibralina.uuid).note, isNull);
    await db.updateNote(douglas.uuid, null);
    saved = await db.all();
    expect(saved.firstWhere((p) => p.uuid == douglas.uuid).note, isNull);
  });
}
