import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import '../characters/combat.dart';
import 'item_group.dart';
import 'detail_section.dart';
import 'power_tile.dart';
import 'status_tile.dart';
import 'resource_panel.dart';
import 'stance_selector.dart';
import 'quick_actions.dart';
import 'counters.dart';

class PlayView extends StatelessWidget {
  final bool wide;
  const PlayView({super.key, this.wide = false});
  @override
  Widget build(BuildContext context) {
    final hero = context.roster.hero;
    return ListView(
      padding: wide
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      children: [
        if (!wide) ...[
          const ResourcePanel(),
          const QuickActions(),
          const StanceSelector(),
        ],
        DetailSection(
          wide: wide,
          title: 'Dons',
          icon: Icons.auto_awesome_outlined,
          initiallyExpanded: true,
          children: [for (final power in hero.powers) PowerTile(power)],
        ),
        DetailSection(
          wide: wide,
          title: 'États et bonus',
          icon: Icons.hourglass_bottom,
          children: [
            const Counters(),
            for (final item in hero.items('statusEffects')) StatusTile(item),
          ],
        ),
        if (!wide)
          ExpansionTile(
            title: const Text('Caractéristiques'),
            children: [
              for (final e in (hero.data['stats'] as Map).entries)
                ListTile(title: Text(e.key), trailing: Text('${e.value} %')),
              Text(hero.data['bio'] ?? ''),
            ],
          ),
        for (final group in {
          if (!wide ||
              MediaQuery.orientationOf(context) == Orientation.landscape)
            'skills': 'Compétences',
          'equipment': 'Équipement',
          'inventory': 'Inventaire',
          'resistances': 'Affinités',
        }.entries)
          ItemGroup(
            group.key,
            group.value,
            key: ValueKey(group.key),
            wide: wide,
          ),
      ],
    );
  }
}
