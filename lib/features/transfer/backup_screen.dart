import 'import_conflicts.dart';
import '../sync/sync_panel.dart';

import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import 'archive_service.dart';
import '../updates/update_dialog.dart';
import '../updates/update_service.dart';
import 'file_transfer.dart';
import '../characters/hero_sheet.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});
  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool working = false;
  Future<void> run(Future<String?> Function() task) async {
    setState(() => working = true);
    String? message;
    try {
      message = await task();
    } catch (error, stack) {
      debugPrint('Backup failed: $error\n$stack');
      message = error is FormatException
          ? error.message
          : 'Opération impossible. Vérifiez le fichier et les autorisations.';
    }
    if (!mounted) {
      return;
    }
    setState(() => working = false);
    if (message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<String?> merge(List<HeroSheet> incoming, {bool sync = true}) async {
    if (incoming.isEmpty || !mounted) {
      return null;
    }
    final state = context.roster;
    if (incoming.map((h) => h.id).toSet().length != incoming.length) {
      throw const FormatException(
        'Plusieurs versions de la même fiche. Importez-les séparément.',
      );
    }
    final existing = state.heroes.map((h) => h.id).toSet();
    final conflicts = incoming.where((h) => existing.contains(h.id)).toList();
    if (conflicts.isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (_) => ImportConflicts(conflicts),
      );
      if (replace == null) {
        return null;
      }
      if (!replace) {
        incoming = incoming.where((h) => !existing.contains(h.id)).toList();
      }
    }
    if (incoming.isNotEmpty) {
      await state.merge(incoming, sync: sync);
    }
    return '${incoming.length} fiche(s) importée(s)';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.roster;
    final transfer = FileTransfer(ArchiveService(state.content.media));
    return PopScope(
      canPop: !working,
      child: Scaffold(
        appBar: AppBar(title: const Text('Données et sauvegardes')),
        body: AbsorbPointer(
          absorbing: working,
          child: ListView(
            children: [
              // Keep the picker caller mounted while Android owns the screen.
              SizedBox(
                height: 4,
                child: working ? const LinearProgressIndicator() : null,
              ),
              ListTile(
                title: Text("Version ${state.content.data['version']}"),
                subtitle: UpdateService.channel.isEmpty
                    ? null
                    : const Text('Vérifier les mises à jour'),
                onTap: UpdateService.channel.isEmpty
                    ? null
                    : () => UpdateDialog.check(
                        context,
                        state.content.data['version'],
                        manual: true,
                      ),
              ),
              ListTile(
                leading: const Icon(Icons.file_open),
                title: const Text('Importer des personnages'),
                subtitle: const Text('Fichiers ZIP ou JSON'),
                onTap: () =>
                    run(() async => merge(await transfer.importFiles())),
              ),
              if (state.mirror != null)
                SyncPanel(run, (incoming) => merge(incoming, sync: false)),
              const Divider(),
              const ListTile(
                title: Text('Exporter une fiche avec ses illustrations'),
              ),
              for (final h in state.heroes)
                ListTile(
                  title: Text(h.name),
                  trailing: const Icon(Icons.download),
                  onTap: () => run(
                    () async => await transfer.exportFile(h)
                        ? 'Archive enregistrée'
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
