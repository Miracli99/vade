import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/features/characters/repository.dart';

import '../../core/theme.dart';
import '../media/artwork.dart';
import '../characters/combat.dart';

class HeroCard extends StatelessWidget {
  final HeroSheet hero;
  final VoidCallback open;
  const HeroCard(this.hero, this.open, {super.key});
  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    margin: const EdgeInsets.only(bottom: 14),
    child: InkWell(
      onTap: open,
      child: Row(
        children: [
          SizedBox(
            width: 96,
            height: 144,
            child: Artwork(hero.data['imageId']),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hero.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: gold,
                      fontFamily: 'serif',
                      fontSize: 21,
                    ),
                  ),
                  Text(
                    "${hero.data['archetype']} · Niv. ${hero.data['level'] ?? 1}",
                  ),
                  const SizedBox(height: 14),
                  Text(
                    "PV ${hero.current('pv')}   •   PSY ${hero.current('psy')}",
                  ),
                ],
              ),
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    ),
  );
}
