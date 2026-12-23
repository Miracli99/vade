import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';

import '../characters/combat.dart';
import 'action_sheet.dart';
import '../media/artwork.dart';

class PowerTile extends StatelessWidget {
  final Json spell;
  const PowerTile(this.spell, {super.key});
  @override
  Widget build(BuildContext context) {
    final hero = context.roster.hero;
    final active = hero.active;
    final enabled = active.contains(spell['id']);
    void launch() => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ActionSheet(spell['name'], spell: spell),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          if (spell['imageId'] != null)
            SizedBox.square(dimension: 38, child: Artwork(spell['imageId'])),
          Expanded(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              onTap: launch,
              title: Text(spell['name']),
              subtitle: Text(
                "${hero.cost(spell, 0)} PSY${enabled ? ' • Actif' : ''}",
              ),
            ),
          ),
          IconButton(
            tooltip: enabled ? 'Désactiver le don' : 'Marquer comme actif',
            isSelected: enabled,
            selectedIcon: const Icon(Icons.check_circle),
            icon: const Icon(Icons.radio_button_unchecked),
            onPressed: () {
              if (enabled) {
                active.remove(spell['id']);
              } else {
                active.add(spell['id']);
              }
              context.persist(hero.patch({'activeSpellIds': active.toList()}));
            },
          ),
          TextButton(onPressed: launch, child: const Text('Lancer')),
        ],
      ),
    );
  }
}
