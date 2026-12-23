import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';
import 'package:vade_retro/features/characters/templates.dart';
import 'package:vade_retro/features/media/media_repository.dart';
import 'package:vade_retro/features/sync/sync_repository.dart';
import 'package:vade_retro/features/sync/tree.dart';
import 'package:vade_retro/features/sync/index_store.dart';

class MemoryTree implements Tree {
  final files = <String, Uint8List>{};
  final written = <String>[], reads = <String>[];
  String? fail;
  @override
  Future<Uint8List?> read(String path) async {
    reads.add(path);
    return files[path];
  }

  @override
  Future<void> write(String path, Uint8List bytes) async {
    written.add(path);
    if (fail == path) {
      files[path] = Uint8List(0);
      throw StateError('interrupted');
    }
    files[path] = bytes;
  }

  @override
  Future<List<String>> list(String path) async => files.keys
      .toList()
      .reversed
      .where((p) => p.startsWith('$path/'))
      .map((p) => p.substring(path.length + 1).split('/').first)
      .toSet()
      .toList();
  @override
  Future<void> remove(String path) async {
    files.remove(path);
  }
}

class SharedMedia extends MediaRepository {
  SharedMedia()
    : super([
        {'id': 'shared', 'origin': 'custom', 'category': 'inventory'},
      ]);
  @override
  Future<Uint8List> read(String id) async => Uint8List.fromList([1, 2, 3]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HeroSheet hero;
  late MemoryTree tree;
  late SyncRepository sync;
  setUp(() async {
    final Json data = jsonDecode(
      await rootBundle.loadString('assets/content.json'),
    );
    hero = createHero(rows(data['classes']).last, 'Lune');
    tree = MemoryTree();
    sync = SyncRepository(tree, SharedMedia());
  });
  test('rename keeps stable folder, unchanged sheets are skipped', () async {
    final other = hero.patch({'id': 'other'});
    await sync.write([hero, other]);
    tree.written.clear();
    final renamed = hero.patch({'name': 'Jour'});
    await sync.write([renamed, other]);
    expect(
      tree.written.where((p) => p.startsWith('characters/')).single,
      startsWith(folder(hero.id)),
    );
    tree.reads.clear();
    expect((await sync.read([hero, other])).single.name, 'Jour');
    expect(tree.reads.where((p) => p.startsWith('characters/')).length, 1);
  });
  test('shared image retained until both generations release it', () async {
    final one = hero.patch({'imageId': 'shared'});
    final two = one.patch({'id': 'second'});
    await sync.write([one, two]);
    await sync.write([two]);
    await sync.write([hero]);
    expect(tree.files.keys.where((p) => p.startsWith('media/')), hasLength(1));
    await sync.write([hero]);
    expect(tree.files.keys.where((p) => p.startsWith('media/')), isEmpty);
  });
  test('interrupted index write falls back to last valid generation', () async {
    await sync.write([hero]);
    tree.fail = 'index.json';
    await expectLater(sync.write([hero.change('pv', -1)]), throwsStateError);
    expect((await sync.read([])).single.data, hero.data);
  });
  test(
    'recovery selects newest snapshot without deleting older ones',
    () async {
      await sync.write([hero]);
      await sync.write([hero.change('pv', -2)]);
      tree.files.remove('index.json');
      tree.files.remove('index.previous.json');
      expect((await sync.read([])).single.data['pv']['current'], 8);
      expect(tree.files, hasLength(2));
    },
  );
  test('stale writer cannot replace a changed index', () async {
    await sync.write([hero]);
    await sync.read([hero]);
    final expected = sync.readRevision;
    await sync.write([hero.change('pv', -2)]);
    await expectLater(
      sync.write([hero], expected: expected),
      throwsFormatException,
    );
    expect((await sync.read([])).single.data['pv']['current'], 8);
  });
  test('rebuild without index preserves unrelated files', () async {
    await sync.write([hero]);
    tree.files['index.json'] = Uint8List(0);
    tree.files['save.zip'] = Uint8List(0);
    final restored = await sync.read([]);
    expect(restored.single.name, 'Lune');
    await sync.write(restored);
    expect(tree.files.containsKey('save.zip'), isTrue);
    expect(await sync.store.load(), isNotNull);
  });
}
