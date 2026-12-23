import 'package:sqflite/sqflite.dart';

class LastPlayed {
  final Database db;
  LastPlayed(this.db);
  Future<String?> read() async {
    await db.execute(
      'CREATE TABLE IF NOT EXISTS last_played(slot INTEGER PRIMARY KEY, hero TEXT NOT NULL)',
    );
    final rows = await db.query('last_played', limit: 1);
    return rows.firstOrNull?['hero'] as String?;
  }

  Future<void> remember(String id) async {
    await db.insert('last_played', {
      'slot': 1,
      'hero': id,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
