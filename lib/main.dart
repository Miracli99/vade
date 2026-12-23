import 'features/sync/mirror.dart';
import 'features/media/legacy_aliases.dart';

import 'dart:convert';
import 'dart:io';

import 'package:sqflite/sqflite.dart';

import 'features/characters/legacy_storage.dart';

import 'features/home/last_played.dart';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'core/companion.dart';
import 'core/content.dart';
import 'core/roster.dart';
import 'features/characters/hero_sheet.dart';
import 'features/characters/local_repository.dart';
import 'features/media/media_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final Json data = jsonDecode(
      await rootBundle.loadString('assets/content.json'),
    );
    final spec = await rootBundle.loadString('pubspec.yaml');
    data['version'] = RegExp(
      r'^version: (\d+\.\d+\.\d+)\+',
      multiLine: true,
    ).firstMatch(spec)!.group(1);
    final root = await getApplicationDocumentsDirectory();
    final media = MediaRepository(
      rows(data['library']),
      Directory('${root.path}/media'),
    );
    await media.restore();
    final repo = await LocalRepository.open(
      rows(data['characters']),
      legacy: () async => readLegacyStorage(
        '${await getDatabasesPath()}/RKStorage',
        await getApplicationSupportDirectory(),
        media,
      ),
    );
    final heroes = await repo.load();
    await migrateAliases(media, repo, heroes);
    final mirror = Mirror(File('${root.path}/mirror.json'), media);
    await mirror.restore();
    final last = LastPlayed(repo.db);
    final activeId = await last.read();
    runApp(
      Companion(
        Roster(
          repo,
          Content(data, media),
          heroes,
          mirror: mirror,
          lastPlayed: last,
          activeId: activeId,
        ),
      ),
    );
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Lecture impossible. Relancez Vade Retro.')),
        ),
      ),
    );
  }
}
