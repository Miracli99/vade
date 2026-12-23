import 'dart:io';

import 'package:vade_retro/features/media/usage.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';
import 'package:vade_retro/features/media/media_repository.dart';

void main() {
  test(
    'nested and shared references block removal until last usage disappears',
    () async {
      final dir = await Directory.systemTemp.createTemp('vade-media');
      addTearDown(() => dir.delete(recursive: true));
      final id = 'a' * 64;
      final repo = MediaRepository([
        {'id': id, 'origin': 'custom'},
      ], dir);
      final hero = HeroSheet({
        'name': 'A',
        'equipment': [
          {
            'grantedSpells': [
              {'imageId': id},
            ],
          },
        ],
      });
      final second = HeroSheet({'name': 'B', 'imageId': id});
      for (final suffix in ['.webp', '.thumb.webp', '.json']) {
        await repo.file(id, suffix).writeAsString('test');
      }
      expect(findUsages(id, [hero, second]).map((u) => u.index), [0, 1]);
      expect(repo.uses(id, [hero, second]), ['A', 'B']);
      await expectLater(repo.remove(id, [hero]), throwsStateError);
      expect(await repo.file(id).exists(), isTrue);
      await repo.remove(id, []);
      expect(await dir.list().isEmpty, isTrue);
    },
  );
}
