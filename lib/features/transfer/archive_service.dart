import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

import '../characters/hero_sheet.dart';
import '../media/media_repository.dart';
import 'validate.dart';
import '../sync/tree.dart';

class ArchiveService {
  final MediaRepository media;
  ArchiveService(this.media);
  static const limit = 100 * 1024 * 1024;
  static const legacy = 'vade-sync-asset://';
  Future<List<HeroSheet>> migrate(Tree folder) async {
    final heroes = <HeroSheet>[];
    for (final file in await folder.list('')) {
      if (!RegExp(r'\.(zip|json)$', caseSensitive: false).hasMatch(file) ||
          file.startsWith('index.')) {
        continue;
      }
      final bytes = await folder.read(file);
      if (bytes != null) {
        heroes.addAll(await decode(bytes));
      }
    }
    return heroes;
  }

  Future<Uint8List> encode(List<HeroSheet> heroes) async {
    final zip = Archive();
    final data = heroes.map((h) => h.data).toList();
    final entries = <Json>[];
    final refs = references(data);
    if (refs.length > 100) {
      throw const FormatException('Exporter les personnages séparément');
    }
    for (final id in refs) {
      final bytes = await media.read(id);
      final item = media.catalog[id]!;
      final path = 'media/${entries.length}.webp';
      zip.addFile(ArchiveFile.bytes(path, bytes));
      entries.add({
        'id': id,
        'path': path,
        'label': item['label'],
        'category': item['category'],
        'origin': item['origin'] ?? 'builtin',
        'mimeType': 'image/webp',
        'contentHash': sha256.convert(bytes).toString(),
      });
    }
    zip.addFile(
      ArchiveFile.bytes(
        'character.json',
        utf8.encode(
          jsonEncode({
            'version': 4,
            'exportedAt': DateTime.now().toUtc().toIso8601String(),
            'characters': data,
            'media': entries,
          }),
        ),
      ),
    );
    if (zip.fold<int>(0, (total, f) => total + f.size) > limit) {
      throw const FormatException('Contenu supérieur à 100 Mo');
    }
    final bytes = ZipEncoder().encode(zip);
    if (bytes.length > limit) {
      throw const FormatException('Archive supérieure à 100 Mo');
    }
    return Uint8List.fromList(bytes);
  }

  Future<List<HeroSheet>> decode(Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > limit) {
      throw const FormatException('Taille de fichier invalide');
    }
    final zip = bytes.first == 80 ? ZipDecoder().decodeBytes(bytes) : null;
    if (zip != null &&
        (zip.length > 110 || zip.fold<int>(0, (s, f) => s + f.size) > limit)) {
      throw const FormatException('Archive trop volumineuse');
    }
    Uint8List read(String path) {
      final entry = zip?.findFile(path);
      if (entry == null || !entry.isFile) {
        throw const FormatException('Archive incomplète');
      }
      return entry.content;
    }

    final dynamic manifest = jsonDecode(
      utf8.decode(zip == null ? bytes : read('character.json')),
    );
    if (zip != null &&
        (manifest is! Json || ![3, 4].contains(manifest['version']))) {
      throw const FormatException('Version ZIP inconnue');
    }
    final list = manifest is List
        ? manifest
        : manifest['characters'] ?? [manifest['character'] ?? manifest];
    final heroes = rows(list).map(validate).toList();
    if (heroes.isEmpty ||
        heroes.map((h) => h.id).toSet().length != heroes.length) {
      throw const FormatException('Fiches absentes ou dupliquées');
    }
    final ids = <String, String>{};
    if (zip != null && manifest['version'] == 4) {
      final entries = rows(manifest['media']);
      if (entries.length > 100) {
        throw const FormatException('Trop d’images');
      }
      for (final entry in entries) {
        final String id = entry['id'];
        if (media.catalog[id]?['file'] != null) {
          continue;
        }
        final payload = read(entry['path']);
        final expected = entry['contentHash'];
        if (expected != null &&
            sha256.convert(payload).toString() != expected) {
          throw const FormatException('Illustration endommagée');
        }
        ids[id] = await media.add(payload, entry['label'], entry['category']);
      }
    }
    Future<void> migrate(Object? node) async {
      if (node is List) {
        for (final child in node) {
          await migrate(child);
        }
      }
      if (node is! Json) {
        return;
      }
      final url = node.remove('imageUrl');
      node.remove('imageModule');
      if (node['imageId'] case String id) {
        node['imageId'] = ids[id] ?? id;
        if (!media.catalog.containsKey(node['imageId'])) {
          throw const FormatException('Image référencée introuvable');
        }
      } else if (url is String && url.isNotEmpty) {
        final payload = url.startsWith(legacy)
            ? read(Uri.decodeComponent(url.substring(legacy.length)))
            : url.startsWith('data:image/')
            ? base64Decode(url.split(',').last)
            : null;
        if (payload == null) {
          throw const FormatException('Image externe absente du fichier');
        }
        node['imageId'] = await media.add(
          payload,
          node['name'] ?? 'Import',
          'inventory',
        );
      }
      for (final child in node.values) {
        await migrate(child);
      }
    }

    for (final h in heroes) {
      await migrate(h.data);
    }
    return heroes;
  }
}
