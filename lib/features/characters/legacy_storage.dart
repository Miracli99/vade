import 'dart:convert';
import 'dart:io';

import 'package:sqflite/sqflite.dart';

import '../media/media_repository.dart';
import '../transfer/validate.dart';
import 'hero_sheet.dart';

typedef LegacyData = ({List<Json> characters, String? selected});

Future<LegacyData?> readLegacyStorage(
  String path,
  Directory files,
  MediaRepository media,
) async {
  if (!await databaseExists(path)) return null;
  final db = await openDatabase(path, readOnly: true, singleInstance: false);
  final Map<String, String> values;
  try {
    values = {
      for (final row in await db.query(
        'catalystLocalStorage',
        where: 'key IN (?,?,?)',
        whereArgs: [
          'vade-retro.characters.v1',
          'vade-retro.selected-character.v1',
          'vade-retro.media.v1',
        ],
      ))
        row['key'] as String: row['value'] as String,
    };
  } finally {
    await db.close();
  }
  final aliases = <String, String>{};
  for (final item in rows(jsonDecode(values['vade-retro.media.v1'] ?? '[]'))) {
    final String name = item['fileName'];
    if (!RegExp(r'^[a-zA-Z0-9_-]+\.[a-zA-Z0-9]+$').hasMatch(name)) {
      throw const FormatException('Nom de média invalide');
    }
    final file = File('${files.path}/media/$name');
    if (await file.exists()) {
      aliases[item['id']] = await media.add(
        await file.readAsBytes(),
        item['label'] ?? name,
        item['category'] ?? 'characters',
      );
    }
  }
  final raw = values['vade-retro.characters.v1'];
  if (raw == null) return null;
  final characters = rows(
    jsonDecode(
      raw,
      reviver: (key, value) =>
          key == 'imageId' ? aliases[value] ?? value : value,
    ),
  );
  for (final character in characters) {
    validate(character);
  }
  return (
    characters: characters,
    selected: values['vade-retro.selected-character.v1'],
  );
}
