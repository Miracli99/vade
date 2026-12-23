import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/features/characters/repository.dart';

import 'artwork.dart';
import 'usage.dart';

class MediaDetails extends StatelessWidget {
  final Json item;
  final List<Usage> uses;
  final ValueChanged<int> open;
  const MediaDetails(this.item, this.uses, this.open, {super.key});
  @override
  Widget build(BuildContext context) {
    final String id = item['id'];
    return AlertDialog(
      title: Text(item['label']),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 360,
              height: 280,
              child: InteractiveViewer(child: Artwork(id, large: true)),
            ),
            if (uses.isEmpty) const Text('Aucune utilisation'),
            for (final usage in uses)
              ListTile(
                title: Text(usage.name),
                subtitle: Text(usage.slot),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => open(usage.index),
              ),
          ],
        ),
      ),
      actions: [
        if (item['origin'] == 'custom' && uses.isEmpty)
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
      ],
    );
  }
}
