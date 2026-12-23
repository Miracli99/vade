import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

class Counters extends StatelessWidget {
  const Counters({super.key});
  @override
  Widget build(BuildContext context) {
    final hero = context.roster.hero;
    return Column(
      children: [
        for (final e in {
          'attackBonus': 'Attaque',
          'advantagePoints': 'Avantages',
          'disadvantagePoints': 'Désavantages',
          'pv': 'Bouclier',

          'armor': 'Bonus d’armure',
        }.entries)
          Builder(
            builder: (context) {
              final pool = hero.data[e.key] is Map;
              final int value = pool
                  ? hero.data[e.key]['bonus']
                  : hero.number(e.key);
              return Row(
                children: [
                  Expanded(child: Text(e.value)),
                  Text('$value'),
                  for (final delta in [-1, 1])
                    IconButton(
                      tooltip: '${e.value} ${delta > 0 ? "+1" : "−1"}',
                      icon: Icon(delta < 0 ? Icons.remove : Icons.add),
                      onPressed: value + delta < 0
                          ? null
                          : () => context.persist(
                              hero.patch({
                                e.key: pool
                                    ? {
                                        ...hero.data[e.key]
                                            as Map<String, dynamic>,
                                        'bonus': value + delta,
                                      }
                                    : value + delta,
                              }),
                            ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}
