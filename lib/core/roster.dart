import '../features/sync/mirror.dart';

import 'package:flutter/foundation.dart';

import '../features/characters/repository.dart';
import 'content.dart';
import '../features/home/last_played.dart';

class Roster extends ChangeNotifier {
  final CharacterRepository repo;
  final Content content;
  final List<HeroSheet> heroes;
  Roster(
    this.repo,
    this.content,
    List<HeroSheet> initial, {
    this.mirror,
    this.lastPlayed,
    String? activeId,
  }) : heroes = [...initial] {
    final index = heroes.indexWhere((h) => h.id == activeId);
    if (index >= 0) {
      selected = index;
    }
  }
  final LastPlayed? lastPlayed;
  final Mirror? mirror;
  int selected = 0;
  bool busy = false;
  HeroSheet get hero => heroes[selected];
  Future<void> select(int index) async {
    selected = index;
    notifyListeners();
    try {
      await lastPlayed?.remember(hero.id);
    } catch (e) {
      debugPrint('Dernière fiche non mémorisée : $e');
    }
  }

  Future<void> _write(
    Future<void> Function() operation, {
    bool sync = true,
  }) async {
    if (busy) {
      throw StateError('Enregistrement en cours');
    }
    busy = true;
    notifyListeners();
    try {
      await operation();
      if (sync) {
        await mirror?.push(heroes);
      }
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> save(HeroSheet sheet) => _write(() async {
    await repo.save(sheet);
    final index = heroes.indexWhere((h) => h.id == sheet.id);
    if (index < 0) {
      heroes.add(sheet);
      selected = heroes.length - 1;
    } else {
      heroes[index] = sheet;
    }
  });
  Future<void> merge(List<HeroSheet> incoming, {bool sync = true}) =>
      _write(() async {
        await repo.merge(incoming);
        final updated = {
          for (final h in heroes) h.id: h,
          for (final h in incoming) h.id: h,
        };
        heroes
          ..clear()
          ..addAll(updated.values);
      }, sync: sync);
  Future<void> delete() => _write(() async {
    if (heroes.length < 2) {
      throw StateError('Dernier personnage');
    }
    await repo.remove(hero.id);
    heroes.removeAt(selected);
    selected = 0;
  });
}
