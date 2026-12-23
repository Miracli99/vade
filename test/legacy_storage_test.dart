import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:vade_retro/features/characters/legacy_storage.dart';
import 'package:vade_retro/features/media/media_repository.dart';

void main() {
  test('legacy database is read without replacing the originals', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = await Directory.systemTemp.createTemp();
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/RKStorage';
    Future<LegacyData?> load() =>
        readLegacyStorage(path, dir, MediaRepository([]));
    expect(await load(), isNull);
    final db = await openDatabase(path);
    await db.execute(
      'CREATE TABLE catalystLocalStorage(key TEXT PRIMARY KEY,value TEXT)',
    );
    final hero = jsonDecode(
      await File('assets/content.json').readAsString(),
    )['characters'][0];
    await db.insert('catalystLocalStorage', {
      'key': 'vade-retro.characters.v1',
      'value': jsonEncode([hero]),
    });
    await db.insert('catalystLocalStorage', {
      'key': 'vade-retro.selected-character.v1',
      'value': hero['id'],
    });
    await db.close();
    expect((await load())!.selected, hero['id']);
    expect((await load())!.characters.single['name'], hero['name']);
  });
}
