import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import 'section_editor.dart';

class Manage extends StatelessWidget {
  final VoidCallback onDeleted;
  const Manage(this.onDeleted, {super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.roster;
    return ListView(
      children: [
        for (final key in [
          'profile',
          'stats',
          'skills',
          'spells',
          'equipment',
          'inventory',
          'statusEffects',
          'resistances',
        ])
          ListTile(
            leading: Icon(
              const {
                'profile': Icons.person_outline,
                'stats': Icons.tune,
                'skills': Icons.school_outlined,
                'spells': Icons.auto_awesome_outlined,
                'equipment': Icons.shield_outlined,
                'inventory': Icons.backpack_outlined,
                'statusEffects': Icons.hourglass_bottom,
                'resistances': Icons.balance,
              }[key],
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(sections[key]!),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SectionEditor(state.hero, key)),
            ),
          ),
        if (state.heroes.length > 1)
          TextButton.icon(
            icon: const Icon(Icons.delete_outline),
            label: const Text('Supprimer ce personnage'),
            onPressed: () async {
              if (await context.confirm(
                'Supprimer ${state.hero.name} ?',
                'Cette action est définitive.',
                'Supprimer',
              )) {
                try {
                  await state.delete();
                  if (context.mounted) {
                    onDeleted();
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Suppression impossible.')),
                    );
                  }
                }
              }
            },
          ),
      ],
    );
  }
}
