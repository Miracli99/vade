import 'dart:io';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../characters/hero_sheet.dart';

Set<String> references(Object? value) {
  final result = <String>{};
  void visit(Object? node) {
    if (node is Map) {
      if (node['imageId'] case String id) {
        result.add(id);
      }
      node.values.forEach(visit);
    }
    if (node is List) {
      node.forEach(visit);
    }
  }

  visit(value);
  return result;
}

class MediaRepository {
  final Directory? directory;
  final Map<String, Json> catalog = {};
  MediaRepository(List<Json> builtins, [this.directory]) {
    for (final item in builtins) {
      catalog[item['id']] = item;
    }
  }
  Future<void> restore() async {
    final dir = directory!;
    await dir.create(recursive: true);
    await for (final entry in dir.list()) {
      if (entry is File && entry.path.endsWith('.json')) {
        final Json item = jsonDecode(await entry.readAsString());
        if (RegExp(r'^[a-f0-9]{64}$').hasMatch(item['id'])) {
          catalog[item['id']] = item;
        }
      }
    }
  }

  File file(String id, [String suffix = '.webp']) {
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(id)) {
      throw const FormatException('Image inconnue');
    }
    return File('${directory!.path}/$id$suffix');
  }

  Future<Uint8List> read(String id) async {
    final item = catalog[id];
    if (item == null) {
      throw const FormatException('Illustration manquante');
    }
    if (item['file'] != null) {
      return (await rootBundle.load("assets/${item['file']}")).buffer
          .asUint8List();
    }
    return file(id).readAsBytes();
  }

  Future<String> add(Uint8List bytes, String label, String category) async {
    if (bytes.length > 32 * 1024 * 1024) {
      throw const FormatException('Image trop grande');
    }
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final info = await ui.ImageDescriptor.encoded(buffer);
    final w = info.width, h = info.height;
    info.dispose();
    buffer.dispose();
    if (w * h > 64000000) {
      throw const FormatException('Image trop grande');
    }
    Future<Uint8List> resize(int limit) {
      final ratio = (limit / (w > h ? w : h)).clamp(0.0, 1.0);
      return FlutterImageCompress.compressWithList(
        bytes,
        minWidth: (w * ratio).round().clamp(1, limit),
        minHeight: (h * ratio).round().clamp(1, limit),
        quality: 82,
        format: CompressFormat.webp,
      );
    }

    final normalized =
        w <= 1600 &&
            h <= 1600 &&
            bytes.length > 12 &&
            ascii.decode(bytes.sublist(8, 12), allowInvalid: true) == 'WEBP'
        ? bytes
        : await resize(1600);
    final id = sha256.convert(normalized).toString();
    if (catalog.containsKey(id)) {
      return id;
    }
    final meta = {
      'id': id,
      'label': label,
      'category': category,
      'origin': 'custom',
    };
    await file(id).writeAsBytes(normalized, flush: true);
    await file(id, '.thumb.webp').writeAsBytes(await resize(320), flush: true);
    final temp = await file(
      id,
      '.tmp',
    ).writeAsString(jsonEncode(meta), flush: true);
    await temp.rename(file(id, '.json').path);
    catalog[id] = meta;
    return id;
  }

  List<String> uses(String id, List<HeroSheet> heroes) => [
    for (final hero in heroes)
      if (references(hero.data).contains(id)) hero.name,
  ];
  Future<void> remove(String id, List<HeroSheet> heroes) async {
    if (catalog[id]?['origin'] != 'custom' || uses(id, heroes).isNotEmpty) {
      throw StateError('Suppression impossible');
    }
    await file(id, '.json').delete();
    catalog.remove(id);
    await file(id).delete();
    await file(id, '.thumb.webp').delete();
  }
}
