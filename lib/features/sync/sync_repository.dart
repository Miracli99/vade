import 'dart:convert';

import '../characters/hero_sheet.dart';
import '../media/media_repository.dart';
import '../transfer/validate.dart';
import 'index_store.dart';
import 'tree.dart';

class SyncRepository {
  final IndexStore store;
  final MediaRepository media;
  String? readRevision;
  Tree get tree => store.tree;
  SyncRepository(Tree tree, this.media) : store = IndexStore(tree);

  Future<List<HeroSheet>> read(List<HeroSheet> local) async {
    final primary = await store.load();
    readRevision = primary == null ? 'absent' : digest(serialize(primary));
    final index = primary ?? await store.load('index.previous.json');
    if (index == null) {
      return rebuild();
    }
    final hashes = {for (final h in local) h.id: digest(serialize(h.data))};
    final result = <HeroSheet>[];
    for (final entry in rows(index['characters'])) {
      if (hashes[entry['id']] == entry['hash']) {
        continue;
      }
      final bytes = await tree.read(location(entry));
      if (bytes == null || digest(bytes) != entry['hash']) {
        throw const FormatException('Fiche du miroir incomplète');
      }
      final hero = validate(jsonDecode(utf8.decode(bytes)));
      if (hero.id != entry['id']) {
        throw const FormatException('Identifiant incohérent');
      }
      result.add(hero);
    }
    return restoreImages(result, rows(index['media']));
  }

  Future<List<HeroSheet>> restoreImages(
    List<HeroSheet> heroes,
    List<Json> entries,
  ) async {
    final ids = <String, String>{};
    for (final id in references(heroes.map((h) => h.data).toList())) {
      if (media.catalog.containsKey(id)) {
        continue;
      }
      final item = entries.where((e) => e['id'] == id).firstOrNull;
      if (item == null) {
        throw const FormatException('Illustration absente du miroir');
      }
      final bytes = await tree.read("media/${item['file']}");
      if (bytes == null || digest(bytes) != item['hash']) {
        throw const FormatException('Image du miroir incomplète');
      }
      ids[id] = await media.add(bytes, id, item['category']);
    }
    void remap(Object? value) {
      if (value is List) {
        value.forEach(remap);
      }
      if (value is Json) {
        if (ids.containsKey(value['imageId'])) {
          value['imageId'] = ids[value['imageId']];
        }
        value.values.forEach(remap);
      }
    }

    for (final hero in heroes) {
      remap(hero.data);
    }
    return heroes;
  }

  Future<List<HeroSheet>> rebuild() async {
    final found = <String, HeroSheet>{};
    for (final dir in await tree.list('characters')) {
      if (!RegExp(r'^character-[a-zA-Z0-9_-]+$').hasMatch(dir)) {
        continue;
      }
      for (final file in await tree.list('characters/$dir')) {
        if (!RegExp(r'^character-[a-f0-9]{12}\.json$').hasMatch(file)) {
          continue;
        }
        final bytes = await tree.read('characters/$dir/$file');
        if (bytes == null ||
            file != 'character-${digest(bytes).substring(0, 12)}.json') {
          continue;
        }
        final hero = validate(jsonDecode(utf8.decode(bytes)));
        if (folder(hero.id) != 'characters/$dir') {
          continue;
        }
        // Recovery never removes older snapshots.
        found.putIfAbsent(hero.id, () => hero);
      }
    }
    final entries = <Json>[];
    for (final name in await tree.list('media')) {
      if (!RegExp(r'^[a-f0-9]{64}\.(webp|png)$').hasMatch(name)) {
        continue;
      }
      final hash = name.substring(0, 64);
      for (final id in [hash, 'custom-${hash.substring(0, 32)}']) {
        entries.add({
          'id': id,
          'file': name,
          'hash': hash,
          'category': 'inventory',
        });
      }
    }
    return restoreImages(found.values.toList(), entries);
  }

  Future<void> write(List<HeroSheet> heroes, {String? expected}) async {
    final current = await store.load();
    final base = current == null ? 'absent' : digest(serialize(current));
    if (expected != null && expected != base) {
      throw const FormatException(
        'Dossier modifié. Actualisez avant de réessayer.',
      );
    }
    final previous = await store.load('index.previous.json');
    final old = current ?? previous;
    final entries = <Json>[], images = <Json>[];
    for (final h in heroes) {
      final bytes = serialize(h.data);
      final hash = digest(bytes);
      final existing = rows(old?['characters'])
          .where((e) => e['id'] == h.id && e['hash'] == hash)
          .firstOrNull;
      if (existing != null) {
        entries.add(existing);
        continue;
      }
      final entry = {
        'id': h.id,
        'directory': folder(h.id),
        'name': h.name,
        'hash': hash,
        'file': 'character-${hash.substring(0, 12)}.json',
        'updatedAt': stamp(),
      };
      await store.verified(location(entry), bytes);
      entries.add(entry);
    }
    for (final id in references(heroes.map((h) => h.data).toList())) {
      final item = media.catalog[id];
      if (item == null) {
        throw const FormatException('Illustration manquante');
      }
      if (item['origin'] != 'custom') {
        continue;
      }
      final existing = rows(old?['media'])
          .where((e) => e['id'] == id)
          .firstOrNull;
      if (existing != null) {
        images.add(existing);
        continue;
      }
      final bytes = await media.read(id);
      final hash = digest(bytes);
      await store.verified('media/$hash.webp', bytes);
      images.add({
        'id': id,
        'hash': hash,
        'file': '$hash.webp',
        'category': item['category'],
        'mimeType': 'image/webp',
      });
    }
    final next = {
      'version': 1,
      'syncVersion': (old?['syncVersion'] ?? 0) + 1,
      'characters': entries,
      'media': images,
      'updatedAt': stamp(),
    };
    final latest = await store.load();
    if ((latest == null ? 'absent' : digest(serialize(latest))) != base) {
      throw const FormatException(
        'Dossier modifié pendant la copie. Actualisez avant de réessayer.',
      );
    }
    await store.commit(current, next);
    if (current != null && previous != null) {
      final retained = [current, next];
      final files = {
        for (final index in retained)
          for (final item in rows(index['characters'])) location(item),
      };
      final used = {
        for (final index in retained)
          for (final item in rows(index['media'])) item['file'],
      };
      for (final item in rows(previous['characters'])) {
        if (!files.contains(location(item))) {
          await tree.remove(location(item));
        }
      }
      for (final item in rows(previous['media'])) {
        if (!used.contains(item['file'])) {
          await tree.remove("media/${item['file']}");
        }
      }
    }
  }
}
