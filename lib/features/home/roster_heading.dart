import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import '../editor/create_screen.dart';

class RosterHeading extends StatelessWidget {
  final ValueChanged<int> play;
  const RosterHeading(this.play, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'Autres fiches',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        FilledButton.icon(
          onPressed: () async {
            final created = await Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (_) => const CreateScreen()),
            );
            if (created == true && context.mounted) {
              play(context.roster.selected);
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('Créer'),
        ),
      ],
    ),
  );
}
