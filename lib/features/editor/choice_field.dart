import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/features/characters/repository.dart';

Widget choice(
  Json data,
  String key,
  String title,
  Map<String, String> options,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: options.containsKey(data[key])
          ? data[key]
          : options.keys.first,
      decoration: InputDecoration(labelText: title),
      items: [
        for (final e in options.entries)
          DropdownMenuItem(value: e.key, child: Text(e.value)),
      ],
      onChanged: (v) => data[key] = v,
      onSaved: (v) => data[key] = v,
    ),
  );
}
