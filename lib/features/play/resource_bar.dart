import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import '../characters/combat.dart';

class ResourceBar extends StatelessWidget {
  final String resource, label;
  final Color color;
  const ResourceBar(this.resource, this.label, this.color, {super.key});
  @override
  Widget build(BuildContext context) {
    final hero = context.roster.hero;
    final max = hero.capacity(resource), current = hero.current(resource);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$label   $current / $max',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: max > 0 ? current / max : 0,
                color: color,
                minHeight: 6,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),
        for (final step in [-1, 1])
          IconButton(
            tooltip: step < 0 ? 'Diminuer $label' : 'Augmenter $label',
            onPressed:
                hero.data[resource]['current'] + step < 0 ||
                    hero.data[resource]['current'] + step >
                        hero.data[resource]['max']
                ? null
                : () => context.persist(hero.change(resource, step)),
            icon: Icon(step < 0 ? Icons.remove : Icons.add),
          ),
      ],
    );
  }
}
