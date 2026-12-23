import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';

class ClassField extends StatefulWidget {
  final Json draft;
  const ClassField(this.draft, {super.key});
  @override
  State<ClassField> createState() => _ClassFieldState();
}

class _ClassFieldState extends State<ClassField> {
  @override
  Widget build(BuildContext context) {
    final classes = context.roster.content.classes;
    final draft = widget.draft;
    final option =
        classes.where((e) => e['id'] == draft['archetypeId']).firstOrNull ??
        classes.last;
    final specs = List<String>.from(option['specializations']);
    return Column(
      children: [
        DropdownButtonFormField<String>(
          initialValue: option['id'],
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Classe'),
          items: [
            for (final c in classes)
              DropdownMenuItem(value: c['id'], child: Text(c['label'])),
          ],
          onChanged: (value) {
            final next = classes.firstWhere((c) => c['id'] == value);
            setState(() {
              draft['archetypeId'] = value;
              draft['archetype'] = next['label'];
              draft['specialization'] = next['specializations'].first;
            });
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: ValueKey(option['id']),
          initialValue: draft['specialization'],
          decoration: InputDecoration(
            labelText: 'Spécialisation',
            helperText: specs.join(' • '),
            helperMaxLines: 3,
          ),
          onSaved: (v) => draft['specialization'] = v?.trim(),
        ),
      ],
    );
  }
}
