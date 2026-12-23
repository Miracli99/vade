import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import '../characters/combat.dart';
import 'resource_bar.dart';

class ResourcePanel extends StatelessWidget {
  const ResourcePanel({super.key});
  @override
  Widget build(BuildContext context) {
    final hero = context.roster.hero;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration:
            hero.data['cardBackgroundsEnabled'] == true &&
                context.roster.content.themes.containsKey(hero.data['theme'])
            ? BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(
                    "assets/themes/card/${hero.data['theme']}.webp",
                  ),
                  opacity: 0.22,
                  fit: BoxFit.cover,
                ),
              )
            : null,
        child: Column(
          children: [
            const ResourceBar('pv', 'Vie', Color(0xffe66b61)),
            const ResourceBar('psy', 'Psyché', Color(0xff5d9dff)),
            const ResourceBar('armor', 'Armure', Color(0xff62b87b)),
            Text(
              'Bouclier ${hero.shield}   •   Attaque ${hero.attack}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
      ),
    );
  }
}
