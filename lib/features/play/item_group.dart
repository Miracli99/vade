import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import '../media/artwork.dart';
import 'detail_section.dart';

class ItemGroup extends StatelessWidget {
  final String group, title;
  final bool wide;
  const ItemGroup(this.group, this.title, {super.key, this.wide = false});
  @override
  Widget build(BuildContext context) {
    final hero = context.roster.hero;
    return DetailSection(
      wide: wide,
      initiallyExpanded:
          wide &&
          (group == 'skills' ||
              (group == 'equipment' &&
                  MediaQuery.orientationOf(context) == Orientation.portrait)),
      icon: const {
        'equipment': Icons.shield_outlined,
        'skills': Icons.school_outlined,
        'inventory': Icons.backpack_outlined,
        'resistances': Icons.balance,
      }[group]!,
      title: title,
      children: [
        for (final item in hero.items(group))
          ListTile(
            leading: item['imageId'] == null
                ? null
                : SizedBox.square(
                    dimension: 44,
                    child: Artwork(item['imageId']),
                  ),
            title: Text(item['name'] ?? item['label']),
            subtitle:
                item['notes'] == null &&
                    item['type'] == null &&
                    item['activeEffects'] == null &&
                    item['passiveEffects'] == null
                ? null
                : Text(
                    [
                      item['notes'],
                      item['type'],
                      for (final effect in [
                        ...?item['activeEffects'],
                        ...?item['passiveEffects'],
                      ])
                        "${effect['label']} · ${effect['description']}",
                    ].whereType<String>().join('\n'),
                  ),
            trailing: Text(
              (item['quantity'] ?? item['value'] ?? '').toString(),
              style: wide
                  ? TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : null,
            ),
          ),
      ],
    );
  }
}
