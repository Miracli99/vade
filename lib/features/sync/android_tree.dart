import 'dart:typed_data';

import 'package:saf_util/saf_util.dart';
import 'package:saf_stream/saf_stream.dart';

import 'tree.dart';

class AndroidTree implements Tree {
  final String uri;
  AndroidTree(this.uri);
  final saf = SafUtil();
  final stream = SafStream();
  static Future<AndroidTree?> choose({bool legacy = false}) async {
    final saf = SafUtil();
    final picked = await saf.pickDirectory(
      writePermission: !legacy,
      persistablePermission: !legacy,
    );
    if (picked == null) {
      return null;
    }
    if (legacy || picked.name.toLowerCase() == 'vaderetro') {
      return AndroidTree(picked.uri);
    }
    return AndroidTree((await saf.mkdirp(picked.uri, ['VadeRetro'])).uri);
  }

  List<String> segments(String path) {
    final parts = path.split('/');
    if (parts.any(
      (p) => p.isEmpty || p == '.' || p == '..' || p.contains('\\'),
    )) {
      throw const FormatException('Chemin incorrect');
    }
    return parts;
  }

  @override
  Future<List<String>> list(String path) async {
    final folder = path.isEmpty
        ? uri
        : (await saf.child(uri, segments(path)))?.uri;
    if (folder == null) {
      return [];
    }
    final entries = (await saf.list(folder)).toList()
      ..sort((a, b) => b.lastModified.compareTo(a.lastModified));
    return entries.map((e) => e.name).toList();
  }

  @override
  Future<Uint8List?> read(String path) async {
    final file = await saf.child(uri, segments(path));
    if (file == null) {
      return null;
    }
    if (file.length > 104857600) {
      throw const FormatException('Fichier trop grand');
    }
    return stream.readFileBytes(file.uri);
  }

  @override
  Future<void> write(String path, Uint8List bytes) async {
    final parts = segments(path);
    final name = parts.removeLast();
    final folder = parts.isEmpty ? uri : (await saf.mkdirp(uri, parts)).uri;
    await stream.writeFileBytes(
      folder,
      name,
      name.endsWith('.json') ? 'application/json' : 'image/webp',
      bytes,
      overwrite: true,
    );
  }

  @override
  Future<void> remove(String path) async {
    final item = await saf.child(uri, segments(path));
    if (item != null && !item.isDir) {
      await saf.delete(item.uri, false);
    }
  }
}
