import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/features/characters/repository.dart';

import 'fields.dart';

class Attributes extends StatelessWidget {
  final Json draft;
  const Attributes(this.draft, {super.key});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final e in {
        'pv': 'Vie',
        'psy': 'Psyché',
        'armor': 'Armure',
      }.entries) ...[
        Text(e.value),
        Row(
          children: [
            for (final f in {
              'current': 'Actuel',
              'max': 'Max',
              'bonus': 'Bonus',
            }.entries)
              if (e.key != 'psy' || f.key != 'bonus')
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: field(draft[e.key], f.key, f.value, numeric: true),
                  ),
                ),
          ],
        ),
      ],
      for (final e in {
        'physique': 'Physique',
        'mentale': 'Mental',
        'sociale': 'Social',
      }.entries)
        field(draft['stats'], e.key, e.value, numeric: true, max: 100),
      field(draft, 'attackBonus', 'Bonus d’attaque', numeric: true),
      field(draft, 'advantagePoints', 'Avantages', numeric: true),
      field(draft, 'disadvantagePoints', 'Désavantages', numeric: true),
    ],
  );
}
