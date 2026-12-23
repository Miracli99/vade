import 'dart:convert';
import 'dart:io';

import '../characters/hero_sheet.dart';
import '../media/media_repository.dart';
import 'android_tree.dart';
import 'sync_repository.dart';
import 'index_store.dart';

class Mirror {
  final File settings;
  final MediaRepository media;
  String? uri;
  String? revision;
  bool pending = false;
  Mirror(this.settings, this.media);
  Future<void> restore() async {
    if (!await settings.exists()) {
      return;
    }
    try {
      final Json config = jsonDecode(await settings.readAsString());
      uri = config['uri'];
      revision = config['revision'];
    } catch (e) {
      pending = true;
    }
  }

  Future<void> disable() async {
    if (await settings.exists()) {
      await settings.delete();
    }
    uri = null;
    revision = null;
    pending = false;
  }

  Future<void> connect(
    AndroidTree folder,
    List<HeroSheet> heroes, {
    required String expected,
  }) async {
    final sync = SyncRepository(folder, media);
    await sync.write(heroes, expected: expected);
    final index = await sync.store.load();
    if (index == null) {
      throw const FormatException('Index illisible');
    }
    final fingerprint = digest(serialize(index));
    final temp = await File('${settings.path}.tmp').writeAsString(
      jsonEncode({'uri': folder.uri, 'revision': fingerprint}),
      flush: true,
    );
    await temp.rename(settings.path);
    uri = folder.uri;
    revision = fingerprint;
    pending = false;
  }

  Future<void> push(List<HeroSheet> heroes) async {
    if (uri == null || pending) {
      return;
    }
    try {
      final tree = AndroidTree(uri!);
      final current = await IndexStore(tree).load();
      if (current == null || digest(serialize(current)) != revision) {
        pending = true;
        return;
      }
      await connect(tree, heroes, expected: revision!);
    } catch (e) {
      pending = true;
    }
  }
}
