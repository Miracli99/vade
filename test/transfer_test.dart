import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';
import 'package:vade_retro/features/characters/templates.dart';
import 'package:vade_retro/features/media/media_repository.dart';
import 'package:archive/archive.dart';
import 'package:vade_retro/features/transfer/archive_service.dart';

class ImportMedia extends MediaRepository {
  ImportMedia() : super([]);
  @override
  Future<String> add(Uint8List bytes, String label, String category) async {
    expect(bytes, [1, 2, 3]);
    return 'mapped';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ArchiveService service;
  late HeroSheet hero;
  setUp(() async {
    final Json data = jsonDecode(
      await rootBundle.loadString('assets/content.json'),
    );
    hero = createHero(rows(data['classes']).last, 'Test');
    service = ArchiveService(MediaRepository(rows(data['library'])));
  });
  for (final version in [1, 2]) {
    test('JSON v$version', () async {
      expect(
        (await service.decode(
          utf8.encode(jsonEncode({'version': version, 'character': hero.data})),
        )).single.name,
        'Test',
      );
    });
  }
  test('legacy nested image migrates to imageId', () async {
    final source = hero.patch({
      'inventory': [
        {
          'id': 'item',
          'name': 'Eau',
          'imageUrl': 'vade-sync-asset://images%2Feau.png',
        },
      ],
    });
    final zip = Archive()
      ..addFile(
        ArchiveFile.bytes(
          'character.json',
          utf8.encode(
            jsonEncode({
              'version': 3,
              'characters': [source.data],
            }),
          ),
        ),
      )
      ..addFile(ArchiveFile.bytes('images/eau.png', [1, 2, 3]));
    final result = await ArchiveService(ImportMedia())
        .decode(Uint8List.fromList(ZipEncoder().encode(zip)));
    final item = result.single.items('inventory').single;
    expect(item['imageId'], 'mapped');
    expect(item.containsKey('imageUrl'), false);
  });
  test('ZIP v3', () async {
    final zip = Archive()
      ..addFile(
        ArchiveFile.bytes(
          'character.json',
          utf8.encode(
            jsonEncode({
              'version': 3,
              'characters': [hero.data],
            }),
          ),
        ),
      );
    expect(
      (await service.decode(Uint8List.fromList(ZipEncoder().encode(zip))))
          .single
          .name,
      'Test',
    );
  });
  test('ZIP v4 round trip with shared builtin portrait', () async {
    final portrait = hero.patch({'imageId': 'char-cleric-hunter'});
    final bytes = await service.encode([
      portrait,
      portrait.patch({'id': 'copy'}),
    ]);
    expect(ZipDecoder().decodeBytes(bytes).length, 2);
    expect((await service.decode(bytes)).first.data, portrait.data);
  });
  test('incomplete archives fail before merge', () async {
    await expectLater(
      service.encode([
        hero.patch({'imageId': 'missing'}),
      ]),
      throwsFormatException,
    );
    await expectLater(
      service.decode(utf8.encode('{"characters":[]}')),
      throwsFormatException,
    );
  });
}
