import 'dart:async';
import 'dart:convert';

import 'package:vade_retro/features/sync/mirror.dart';
import 'package:vade_retro/features/sync/sync_panel.dart';

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/features/home/last_played.dart';

import 'package:vade_retro/core/companion.dart';
import 'package:vade_retro/core/roster.dart';
import 'package:vade_retro/core/content.dart';
import 'package:vade_retro/features/media/media_repository.dart';
import 'package:vade_retro/features/characters/local_repository.dart';
import 'package:vade_retro/features/characters/repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Json data;
  setUp(() async {
    data = jsonDecode(await rootBundle.loadString('assets/content.json'));
  });
  testWidgets('folder picker retains its context while backup is busy', (
    tester,
  ) async {
    final media = MediaRepository(rows(data['library']));
    final roster = Roster(
      FakeRepository(),
      Content(data, media),
      rows(data['characters']).map(HeroSheet.new).toList(),
      mirror: Mirror(File('unused.json'), media),
    );
    await tester.pumpWidget(Companion(roster));
    await tester.tap(find.byTooltip('Données et sauvegardes'));
    await tester.pumpAndSettle();
    final panel = find.byType(SyncPanel);
    final caller = tester.element(panel);
    final picker = Completer<String?>();
    final pending = tester.widget<SyncPanel>(panel).run(() => picker.future);
    await tester.pump();
    expect(caller.mounted, isTrue);
    picker.complete(null);
    await pending;
    await tester.pumpAndSettle();
    expect(tester.element(panel), same(caller));
  });
  test('SQLite preserves nested data after reopening', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = Directory.systemTemp.createTempSync();
    final path = '${dir.path}/test.db';
    final repo = await LocalRepository.open(
      rows(data['characters']),
      path: path,
    );
    final hero = (await repo.load()).first;
    final changed = hero.change('pv', -100);
    expect(changed.data['pv']['current'], 0);
    expect(
      changed.change('pv', 100).data['pv']['current'],
      hero.data['pv']['max'],
    );
    final selection = LastPlayed(repo.db);
    await selection.read();
    await selection.remember(changed.id);
    await repo.save(changed);
    await repo.db.close();
    await expectLater(repo.save(hero), throwsA(anything));
    final next = await LocalRepository.open([], path: path);
    expect((await next.load()).first.data, changed.data);
    expect(await LastPlayed(next.db).read(), changed.id);
    await next.merge([
      changed.patch({'id': 'copy'}),
    ]);
    expect(await next.load(), hasLength(3));
    await next.remove('copy');
    expect(await next.load(), hasLength(2));
    await next.db.close();
    dir.deleteSync(recursive: true);
  });
  testWidgets('create, edit a skill and apply damage on a phone', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repo = FakeRepository();
    final state = Roster(
      repo,
      Content(data, MediaRepository(rows(data['library']))),
      rows(data['characters']).map(HeroSheet.new).toList(),
    );
    await tester.pumpWidget(Companion(state));
    Future<void> tap(String label) async {
      final target = find.text(label).first;
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap('Créer');
    await tester.enterText(find.byType(TextField).first, 'Ysée');
    await tester.pumpAndSettle();
    await tap('Libre');
    await tap('Créer le personnage');
    expect(state.hero.name, 'Ysée');
    await tap('Dégâts');
    await tap('Appliquer');
    expect(state.hero.data['pv']['current'], 9);
    await tap('Gérer');
    await tap('Compétences');
    await tester.tap(find.byTooltip('Ajouter • Compétences'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Survie');
    await tester.tap(find.byTooltip('Enregistrer'));
    await tester.pumpAndSettle();
    await tap('Enregistrer');
    expect(state.hero.items('skills').single['name'], 'Survie');
    await tap('Identité et apparence');
    await tester.enterText(find.byType(TextFormField).first, 'Essai');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(state.hero.name, 'Ysée');
  });
  testWidgets('tablet columns scroll independently and survive rotation', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(800, 1280));
    final heroes = rows(data['characters']).map(HeroSheet.new).toList();
    await tester.pumpWidget(
      Companion(
        Roster(
          FakeRepository(),
          Content(data, MediaRepository(rows(data['library']))),
          heroes,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('Créer')).dx,
      greaterThan(tester.getCenter(find.text(heroes.first.name)).dx),
    );
    await tester.tap(find.text(heroes.first.name));
    await tester.pumpAndSettle();
    for (final size in [const Size(800, 1280), const Size(1280, 800)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpAndSettle();
      final life = find.byTooltip('Diminuer Vie');
      final origin = tester.getCenter(life);
      expect(tester.getCenter(find.text('Dons')).dx, greaterThan(origin.dx));
      expect(
        tester.getCenter(find.text('Accueil')).dy,
        greaterThan(size.height - 90),
      );
      expect(find.text('Compétences'), findsOneWidget);
      await tester.tap(find.text('États et bonus'));
      await tester.pumpAndSettle();
      final before = tester.getCenter(find.text('Dons')).dy;
      await tester.drag(find.text('États et bonus'), const Offset(0, -130));
      await tester.pumpAndSettle();
      expect(tester.getCenter(life), origin);
      expect(tester.getCenter(find.text('Dons')).dy, lessThan(before));
      await tester.tap(find.text('Gérer'));
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.text('Identité et apparence')).dx,
        greaterThan(origin.dx),
      );
      await tester.tap(find.text('Jouer'));
      await tester.pumpAndSettle();
    }
  });
  for (final width in [360.0, 1100.0]) {
    testWidgets('Play at $width', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = FakeRepository();
      final heroes = rows(data['characters']).map(HeroSheet.new).toList();
      await tester.pumpWidget(
        Companion(
          Roster(
            repo,
            Content(data, MediaRepository(rows(data['library']))),
            heroes,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(heroes.first.name));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Diminuer Vie'));
      await tester.pumpAndSettle();
      expect(repo.hero?.data['pv']['current'], 17);
      repo.fail = true;
      await tester.tap(find.byTooltip('Diminuer Vie'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Échec'), findsOneWidget);
      expect(find.textContaining('17 / 24'), findsOneWidget);
      for (final label in ['Gérer', 'Histoire', 'Médiathèque', 'Accueil']) {
        await tester.tap(find.text(label).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}

class FakeRepository implements CharacterRepository {
  @override
  Future<void> merge(List<HeroSheet> sheets) async {}
  @override
  Future<void> remove(String id) async {}
  HeroSheet? hero;
  bool fail = false;
  @override
  Future<List<HeroSheet>> load() async => [];
  @override
  Future<void> save(HeroSheet sheet) async {
    if (fail) {
      throw StateError('disk full');
    }
    hero = sheet;
  }
}
