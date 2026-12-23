import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../characters/hero_sheet.dart';
import 'tree.dart';

String digest(List<int> bytes) => sha256.convert(bytes).toString();
String folder(String id) =>
    "characters/character-${id.replaceAll(RegExp('[^a-zA-Z0-9_-]+'), '-')}";
Uint8List serialize(Json data) =>
    utf8.encode(const JsonEncoder.withIndent('  ').convert(data));
String stamp() => DateTime.now().toUtc().toIso8601String();
String location(Json entry) => "${entry['directory']}/${entry['file']}";

class IndexStore {
  final Tree tree;
  IndexStore(this.tree);
  Future<Json?> load([String path = 'index.json']) async {
    final bytes = await tree.read(path);
    if (bytes == null) {
      return null;
    }
    try {
      final Json index = jsonDecode(utf8.decode(bytes));
      if (index['version'] != 1 ||
          index['syncVersion'] is! int ||
          index['characters'] is! List ||
          index['media'] is! List) {
        return null;
      }
      final ids = <String>{};
      for (final entry in rows(index['characters'])) {
        final String hash = entry['hash'];
        if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(hash) ||
            !ids.add(entry['id']) ||
            entry['directory'] != folder(entry['id']) ||
            entry['file'] != 'character-${hash.substring(0, 12)}.json') {
          return null;
        }
      }
      for (final entry in rows(index['media'])) {
        if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(entry['hash']) ||
            ![
              'webp',
              'png',
            ].any((ext) => entry['file'] == "${entry['hash']}.$ext")) {
          return null;
        }
      }
      return index;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> verified(String path, Uint8List bytes) async {
    await tree.write(path, bytes);
    final result = await tree.read(path);
    if (result == null || digest(result) != digest(bytes)) {
      throw const FormatException('Écriture du miroir incomplète');
    }
  }

  Future<void> commit(Json? current, Json next) async {
    if (current != null) {
      await verified('index.previous.json', serialize(current));
    }
    await verified('index.json', serialize(next));
  }
}
