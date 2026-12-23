import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import '../../core/theme.dart';

class AttributeSummary extends StatelessWidget {
  const AttributeSummary({super.key});
  @override
  Widget build(BuildContext context) {
    final stats = context.roster.hero.data['stats'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            for (final entry in {
              'physique': 'Physique',
              'mentale': 'Mental',
              'sociale': 'Social',
            }.entries)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      entry.value,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    Text(
                      "${stats[entry.key] ?? 0} %",
                      style: const TextStyle(
                        fontSize: 20,
                        fontFamily: 'serif',
                        color: gold,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
