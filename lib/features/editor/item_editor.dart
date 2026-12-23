import 'entry_list.dart';

import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';

import '../characters/templates.dart';
import 'groups.dart';
import 'fields.dart';
import 'image_field.dart';

class ItemEditor extends StatefulWidget {
  final String group;
  final Json source;
  const ItemEditor(this.group, this.source, {super.key});
  @override
  State<ItemEditor> createState() => _ItemEditorState();
}

class _ItemEditorState extends State<ItemEditor> {
  final form = GlobalKey<FormState>();
  late final draft = copyJson(widget.source);
  late final group = widget.group;
  late final Json bonuses = draft['bonuses'] ?? {};
  late final tags = {'text': (draft['tags'] ?? []).join(', ')};
  @override
  Widget build(BuildContext context) {
    final spell = group == 'spells' || group == 'grantedSpells';
    return Scaffold(
      appBar: AppBar(
        title: Text(groups[group]!),
        actions: [
          IconButton(
            tooltip: 'Enregistrer',
            icon: const Icon(Icons.check),
            onPressed: () {
              if (!form.currentState!.validate()) {
                return;
              }
              form.currentState!.save();
              if (group == 'statusEffects') {
                draft['bonuses'] = bonuses;
              }
              if (categories.containsKey(group) || group == 'statusEffects') {
                draft['tags'] = (tags['text'] as String)
                    .split(',')
                    .map((s) => s.trim())
                    .where((s) => s.isNotEmpty)
                    .toList();
              }
              Navigator.pop(context, draft);
            },
          ),
        ],
      ),
      body: Form(
        key: form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              field(draft, nameKey(group), 'Nom', required: true),
              if (categories[group] case String category)
                ImageField(draft, category),
              if (group == 'skills')
                field(draft, 'value', 'Valeur', numeric: true, signed: true),
              if (group == 'inventory')
                field(draft, 'quantity', 'Quantité', numeric: true),
              if (group == 'equipment') field(draft, 'category', 'Catégorie'),
              if (group == 'resistances')
                choice(draft, 'type', 'Affinité', {
                  'resistance': 'Résistance',
                  'faiblesse': 'Faiblesse',
                  'immunite': 'Immunité',
                }),
              if (spell) ...[
                field(draft, 'basePsyCost', 'Coût en psyché', numeric: true),
                field(draft, 'damageBonus', 'Bonus de dégâts', numeric: true),
                toggle(draft, 'reducible', 'Réductible en Focus'),
                toggle(draft, 'augmentable', 'Augmentable'),
              ],
              if (spell || group == 'equipment')
                field(draft, 'armorBonus', 'Bonus d’armure', numeric: true),
              if (group == 'statusEffects') ...[
                choice(draft, 'category', 'Type', {
                  'neutral': 'Neutre',
                  'buff': 'Avantage',
                  'debuff': 'Malus',
                }),
                field(draft, 'source', 'Source'),
                toggle(draft, 'active', 'Actif'),
                TextFormField(
                  initialValue: draft['durationTurns']?.toString(),
                  decoration: const InputDecoration(
                    labelText: 'Tours restants • vide si permanent',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isNotEmpty && (int.tryParse(v) ?? -1) < 0
                      ? 'Durée invalide'
                      : null,
                  onSaved: (v) => draft['durationTurns'] = int.tryParse(v!),
                ),
                for (final e in {
                  'attackBonus': 'Attaque',
                  'armorBonus': 'Armure',
                  'pvBonus': 'Vie',
                  'shieldBonus': 'Bouclier',
                }.entries)
                  field(bonuses, e.key, e.value, numeric: true, signed: true),
              ],
              if (categories.containsKey(group) || group == 'statusEffects')
                field(tags, 'text', 'Tags séparés par des virgules'),
              if (spell || group.endsWith('Effects'))
                field(draft, 'description', 'Description', multiline: true)
              else
                field(draft, 'notes', 'Notes', multiline: true),
              if (group == 'equipment') EntryList(draft, 'grantedSpells'),
              if (group == 'equipment' || spell) ...[
                EntryList(draft, 'activeEffects'),
                EntryList(draft, 'passiveEffects'),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
