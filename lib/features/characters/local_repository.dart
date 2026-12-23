import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'repository.dart';
import 'legacy_storage.dart';

class LocalRepository implements CharacterRepository {
  final Database db;
  LocalRepository(this.db);

  static Future<LocalRepository> open(
    List<Json> seeds, {
    String path = 'companion.db',
    Future<LegacyData?> Function()? legacy,
  }) async {
    final db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE characters(id TEXT PRIMARY KEY, body TEXT NOT NULL)',
        );
        final previous = await legacy?.call();
        if (previous?.selected case String id) {
          await db.execute(
            'CREATE TABLE last_played(slot INTEGER PRIMARY KEY, hero TEXT NOT NULL)',
          );
          await db.insert('last_played', {'slot': 1, 'hero': id});
        }
        for (final seed in previous?.characters ?? seeds) {
          await db.insert('characters', {
            'id': seed['id'],
            'body': jsonEncode(seed),
          });
        }
      },
    );
    return LocalRepository(db);
  }

  @override
  Future<List<HeroSheet>> load() async => [
    for (final row in await db.query('characters', orderBy: 'id'))
      HeroSheet(jsonDecode(row['body'] as String)),
  ];
  @override
  Future<void> remove(String id) async {
    await db.delete('characters', where: 'id=?', whereArgs: [id]);
  }

  @override
  Future<void> merge(List<HeroSheet> sheets) async {
    final batch = db.batch();
    for (final sheet in sheets) {
      batch.insert('characters', {
        'id': sheet.id,
        'body': jsonEncode(sheet.data),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> save(HeroSheet sheet) async {
    await db.insert('characters', {
      'id': sheet.id,
      'body': jsonEncode(sheet.data),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
