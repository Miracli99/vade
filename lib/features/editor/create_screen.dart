import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';

import '../characters/templates.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});
  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  int index = 0;
  String name = '';
  String? specialty;
  @override
  Widget build(BuildContext context) {
    final state = context.roster;
    final options = state.content.classes;
    final option = options[index];
    final specs = List<String>.from(option['specializations']);
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau personnage')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: const InputDecoration(labelText: 'Nom'),
            maxLength: 60,
            onChanged: (v) => setState(() => name = v.trim()),
          ),
          Wrap(
            spacing: 6,
            children: [
              for (int i = 0; i < options.length; i++)
                ChoiceChip(
                  label: Text(options[i]['label']),
                  selected: index == i,
                  onSelected: (_) => setState(() {
                    index = i;
                    specialty = null;
                  }),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(option['description']),
          ),
          DropdownButtonFormField<String>(
            key: ValueKey(index),
            initialValue: specs.first,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Spécialisation'),
            items: [
              for (final s in specs) DropdownMenuItem(value: s, child: Text(s)),
            ],
            onChanged: (v) => specialty = v,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: state.busy || name.isEmpty
                ? null
                : () async {
                    final sheet = createHero(
                      option,
                      name,
                    ).patch({'specialization': specialty ?? specs.first});
                    if (await context.persist(sheet) && context.mounted) {
                      Navigator.pop(context, true);
                    }
                  },
            child: const Text('Créer le personnage'),
          ),
        ],
      ),
    );
  }
}
