import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import '../characters/hero_sheet.dart';
import '../transfer/archive_service.dart';
import 'android_tree.dart';
import 'sync_repository.dart';

class SyncPanel extends StatelessWidget {
  final Future<void> Function(Future<String?> Function()) run;
  final Future<String?> Function(List<HeroSheet>) merge;
  const SyncPanel(this.run, this.merge, {super.key});
  Future<String?> sync(BuildContext context, bool choose) async {
    final state = context.roster;
    final mirror = state.mirror!;
    final folder = choose
        ? await AndroidTree.choose()
        : AndroidTree(mirror.uri!);
    if (folder == null) {
      return null;
    }
    final repo = SyncRepository(folder, state.content.media);
    final changes = await repo.read(state.heroes);
    if (!context.mounted) {
      return null;
    }
    if (!await context.confirm(
      'Synchroniser ce dossier ?',
      'Les fiches locales seront copiées dans VadeRetro. ${changes.length} fiche(s) du dossier à examiner.',
      'Continuer',
    )) {
      return null;
    }
    if (changes.isNotEmpty) {
      final result = await merge(changes);
      if (result == null) {
        return null;
      }
    }
    await mirror.connect(folder, state.heroes, expected: repo.readRevision!);
    return 'Dossier synchronisé';
  }

  Future<String?> migrate(BuildContext context) async {
    final archive = ArchiveService(context.roster.content.media);
    final folder = await AndroidTree.choose(legacy: true);
    if (folder == null) {
      return null;
    }
    final heroes = await archive.migrate(folder);
    if (heroes.isEmpty) {
      return 'Aucune fiche dans ce dossier';
    }
    return merge(heroes);
  }

  @override
  Widget build(BuildContext context) {
    final mirror = context.roster.mirror!;
    return Column(
      children: [
        ListTile(
          title: const Text('Sauvegarde automatique'),
          subtitle: Text(
            mirror.pending
                ? 'Copie en attente. Actualisez le dossier.'
                : mirror.uri == null
                ? 'Aucun dossier choisi'
                : 'Activée sur cet appareil',
          ),
          leading: const Icon(Icons.folder_outlined),
          onTap: () => run(() => sync(context, true)),
        ),
        if (mirror.uri != null)
          Wrap(
            children: [
              TextButton(
                onPressed: () => run(() => sync(context, false)),
                child: const Text('Actualiser'),
              ),
              TextButton(
                onPressed: () => run(() async {
                  await mirror.disable();
                  return 'Sauvegarde automatique désactivée';
                }),
                child: const Text('Désactiver'),
              ),
            ],
          ),
        ListTile(
          title: const Text('Migrer un ancien dossier'),
          subtitle: const Text('Les originaux sont conservés.'),
          onTap: () => run(() => migrate(context)),
        ),
      ],
    );
  }
}
