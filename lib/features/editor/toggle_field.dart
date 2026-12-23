import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/features/characters/repository.dart';

Widget toggle(Json data, String key, String label) => StatefulBuilder(
  builder: (context, refresh) => SwitchListTile(
    title: Text(label),
    value: data[key] == true,
    onChanged: (v) => refresh(() => data[key] = v),
  ),
);
