import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';

import '../characters/combat.dart';

class StatusTile extends StatelessWidget {
  final Json item;
  const StatusTile(this.item, {super.key});
  @override
  Widget build(BuildContext context) {
    final hero = context.roster.hero;
    return Column(
      children: [
        SwitchListTile(
          title: Text(item['name']),
          subtitle: Text(item['description'] ?? ''),
          value: item['active'] == true,
          onChanged: (v) => context.persist(
            hero.updateItem('statusEffects', {...item, 'active': v}),
          ),
        ),
        if (item['durationTurns'] != null)
          Row(
            children: [
              Text("${item['durationTurns']} tours"),
              for (final step in [-1, 1])
                IconButton(
                  tooltip: 'Tours $step',
                  onPressed: () => context.persist(hero.duration(item, step)),
                  icon: Icon(step < 0 ? Icons.remove : Icons.add),
                ),
            ],
          ),
      ],
    );
  }
}
