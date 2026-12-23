import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'manifest.dart';
import 'update_service.dart';

class UpdateDialog extends StatefulWidget {
  final UpdateManifest release;
  const UpdateDialog(this.release, {super.key});
  static Future<void> check(
    BuildContext context,
    String version, {
    bool manual = false,
  }) async {
    try {
      final update = await UpdateService().check(version);
      if (!context.mounted) {
        return;
      }
      if (update != null) {
        await showDialog<void>(
          context: context,
          builder: (_) => UpdateDialog(update),
        );
      } else if (manual) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Application à jour.')));
      }
    } catch (e) {
      if (manual && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Vérification impossible hors connexion ou service indisponible.',
            ),
          ),
        );
      }
    }
  }

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  bool working = false, failed = false;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Version ${widget.release.version} disponible'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final line in widget.release.highlights) Text('• $line'),
          if (widget.release.details case final url?)
            TextButton(
              onPressed: () => launchUrl(url),
              child: const Text('Voir les modifications'),
            ),
          if (working) const LinearProgressIndicator(),
          if (failed)
            const Text(
              'Installation indisponible. Vérifiez la connexion et les autorisations Android.',
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Plus tard'),
      ),
      FilledButton(
        onPressed: working
            ? null
            : () async {
                setState(() {
                  working = true;
                  failed = false;
                });
                try {
                  await UpdateService().install(widget.release);
                } catch (e) {
                  failed = true;
                }
                if (mounted) {
                  setState(() => working = false);
                }
              },
        child: const Text('Installer'),
      ),
    ],
  );
}
