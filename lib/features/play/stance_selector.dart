import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

class StanceSelector extends StatelessWidget {
  const StanceSelector({super.key});
  @override
  Widget build(BuildContext context) {
    final hero = context.roster.hero;
    return Wrap(
      alignment: WrapAlignment.spaceEvenly,
      children: [
        for (final e in {
          'focus': 'Focus',
          'combat': 'Combat',
          'defensif': 'Défensif',
        }.entries)
          ChoiceChip(
            label: Text(e.value),
            showCheckmark: false,
            selected: hero.data['stance'] == e.key,
            onSelected: (_) => context.persist(hero.patch({'stance': e.key})),
          ),
      ],
    );
  }
}
