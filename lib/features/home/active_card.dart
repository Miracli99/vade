import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';

import '../characters/combat.dart';
import '../media/artwork.dart';
import '../../core/theme.dart';

class ActiveCard extends StatelessWidget {
  final HeroSheet hero;
  final VoidCallback open;
  const ActiveCard(this.hero, this.open, {super.key});
  @override
  Widget build(BuildContext context) {
    final theme = hero.data['theme'];
    final valid = context.roster.content.themes.containsKey(theme);
    return Card(
      margin: const EdgeInsets.only(bottom: 24),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/themes/${valid ? theme : 'vide'}.webp',
              fit: BoxFit.cover,
              cacheWidth: 840,
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x4405080d), Color(0xff071018)],
                  stops: [0, 0.78],
                ),
              ),
            ),
          ),
          InkWell(
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 82,
                        height: 105,
                        decoration: BoxDecoration(
                          border: Border.all(color: gold),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Artwork(hero.data['imageId']),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "NIVEAU ${hero.data['level'] ?? 1}   ·   RANG ${hero.data['rank'] ?? '5'}",
                              style: const TextStyle(
                                fontSize: 11,
                                letterSpacing: 1.2,
                                color: Color(0xffffdd96),
                              ),
                            ),
                            Text(
                              hero.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'serif',
                                fontSize: 26,
                                color: Colors.white,
                                shadows: [Shadow(blurRadius: 8)],
                              ),
                            ),
                            Text(hero.data['archetype']),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      for (final e in {
                        'pv': ('Vie', 0xffe66b61),
                        'psy': ('Psyché', 0xff5d9dff),
                        'armor': ('Armure', 0xff62b87b),
                      }.entries)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.value.$1,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xffb7c3d0),
                                  ),
                                ),
                                Text(
                                  '${hero.current(e.key)} / ${hero.capacity(e.key)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                LinearProgressIndicator(
                                  value: hero.capacity(e.key) == 0
                                      ? 0
                                      : hero.current(e.key) /
                                            hero.capacity(e.key),
                                  color: Color(e.value.$2),
                                  backgroundColor: Colors.white12,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: open,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Jouer'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
