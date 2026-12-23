import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import '../media/artwork.dart';
import '../../core/theme.dart';

class CharacterHeader extends StatelessWidget {
  final bool wide;
  const CharacterHeader({super.key, this.wide = false});
  @override
  Widget build(BuildContext context) {
    final state = context.roster;
    final data = state.hero.data;
    final theme = state.content.themes.containsKey(data['theme'])
        ? data['theme']
        : 'vide';
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xff071018),
        borderRadius: wide ? BorderRadius.circular(16) : null,
        image: DecorationImage(
          image: AssetImage("assets/themes/$theme.webp"),
          fit: BoxFit.cover,
          opacity: wide ? 0.52 : 0.32,
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: wide ? 16 : 8),
      child: Row(
        children: [
          if (wide)
            Container(
              width: 80,
              height: 100,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: gold),
              ),
              child: Artwork(data['imageId']),
            )
          else
            SizedBox.square(
              dimension: 52,
              child: ClipOval(child: Artwork(data['imageId'])),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (wide)
                  Text(
                    "NIVEAU ${data['level'] ?? 1}   ·   RANG ${data['rank'] ?? '5'}",
                    style: const TextStyle(
                      color: Color(0xffffdd96),
                      letterSpacing: 1.2,
                      fontSize: 11,
                    ),
                  ),
                DropdownButton<int>(
                  isExpanded: true,
                  underline: const SizedBox(),
                  value: state.selected,
                  style: wide
                      ? const TextStyle(
                          color: Colors.white,
                          fontFamily: 'serif',
                          fontSize: 22,
                        )
                      : null,
                  items: [
                    for (int i = 0; i < state.heroes.length; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(
                          state.heroes[i].name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (i) {
                    if (i != null) {
                      state.select(i);
                    }
                  },
                ),
                if (wide)
                  Text(
                    [data['archetype'], data['specialization']]
                        .whereType<String>()
                        .where((v) => v.isNotEmpty)
                        .join(' · '),
                    style: const TextStyle(fontSize: 13),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
