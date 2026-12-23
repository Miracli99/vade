import 'class_field.dart';

import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';

import 'fields.dart';
import 'image_field.dart';

class Profile extends StatelessWidget {
  final Json draft;
  const Profile(this.draft, {super.key});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      ImageField(draft, 'character'),
      field(draft, 'name', 'Nom', required: true),
      ClassField(draft),

      field(draft, 'level', 'Niveau', numeric: true),
      choice(draft, 'rank', 'Rang', {
        for (final rank in ['5', '4', '3', '2', '1', 'S']) rank: rank,
      }),
      choice(
        draft,
        'theme',
        'Thème',
        context.roster.content.themes.cast<String, String>(),
      ),
      toggle(draft, 'cardBackgroundsEnabled', 'Illustrer les cartes'),
      field(draft, 'bio', 'Biographie', multiline: true),
    ],
  );
}
