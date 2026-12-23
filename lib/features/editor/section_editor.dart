import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';

import '../characters/templates.dart';
import '../characters/combat.dart';
import 'groups.dart';
import 'profile.dart';
import 'attributes.dart';
import 'entry_list.dart';

const sections = {
  'profile': 'Identité et apparence',
  'stats': 'Caractéristiques et ressources',
  ...groups,
};

class SectionEditor extends StatefulWidget {
  final HeroSheet source;
  final String section;
  const SectionEditor(this.source, this.section, {super.key});
  @override
  State<SectionEditor> createState() => _SectionEditorState();
}

class _SectionEditorState extends State<SectionEditor> {
  late final draft = copyJson(widget.source.data);
  final form = GlobalKey<FormState>();
  Future<void> save() async {
    if (!form.currentState!.validate()) {
      return;
    }
    form.currentState!.save();
    for (final key in ['pv', 'psy', 'armor']) {
      final Json pool = draft[key];
      if (pool['current'] > pool['max']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Le maximum doit couvrir la valeur actuelle.'),
          ),
        );
        return;
      }
    }
    final sheet = HeroSheet(draft);
    final ids = sheet.powers.map((s) => s['id']).toSet();
    if (await context.persist(
          sheet.patch({
            'activeSpellIds': sheet.active.where(ids.contains).toList(),
          }),
        ) &&
        mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(sections[widget.section]!)),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: FilledButton(
          onPressed: context.roster.busy ? null : save,
          child: const Text('Enregistrer'),
        ),
      ),
    ),
    body: Form(
      key: form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: switch (widget.section) {
          'profile' => Profile(draft),
          'stats' => Attributes(draft),
          _ => EntryList(draft, widget.section),
        },
      ),
    ),
  );
}
