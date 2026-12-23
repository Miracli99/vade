import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/features/characters/repository.dart';

Widget field(
  Json data,
  String key,
  String label, {
  bool numeric = false,
  bool signed = false,
  bool required = false,
  int? max,
  bool multiline = false,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: TextFormField(
      initialValue: data[key]?.toString() ?? (numeric ? '0' : ''),
      decoration: InputDecoration(labelText: label),
      minLines: multiline ? 3 : 1,
      maxLines: multiline ? 8 : 1,
      keyboardType: numeric
          ? TextInputType.numberWithOptions(signed: signed)
          : multiline
          ? TextInputType.multiline
          : TextInputType.text,
      validator: (value) {
        if (required && (value ?? '').trim().isEmpty) {
          return 'Champ obligatoire';
        }
        if (numeric) {
          final n = int.tryParse(value ?? '');
          if (n == null || (!signed && n < 0) || (max != null && n > max)) {
            return 'Valeur incorrecte';
          }
        }
        return null;
      },
      onSaved: (v) => data[key] = numeric ? int.parse(v!) : v!.trim(),
    ),
  );
}
