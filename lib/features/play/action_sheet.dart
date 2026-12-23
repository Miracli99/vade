import 'package:material_ui/material_ui.dart';
import 'package:vade_retro/core/scope.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';

import '../characters/combat.dart';

class ActionSheet extends StatefulWidget {
  final String action;
  final Json? spell;
  const ActionSheet(this.action, {this.spell, super.key});
  @override
  State<ActionSheet> createState() => _ActionSheetState();
}

class _ActionSheetState extends State<ActionSheet> {
  bool piercing = false;
  late int amount = widget.spell == null ? 1 : 0;
  @override
  Widget build(BuildContext context) {
    final hero = context.roster.hero;
    final spell = widget.spell;
    final price = spell == null ? 0 : hero.cost(spell, amount);
    final canPay = price <= hero.current('psy');
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.action,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (spell != null) ...[
              Text(spell['description'] ?? ''),
              for (final effect in [
                ...rows(spell['activeEffects']),
                ...rows(spell['passiveEffects']),
              ])
                Text("${effect['label']} · ${effect['description']}"),
              if ((spell['damageBonus'] ?? 0) > 0)
                Text("Dégâts +${spell['damageBonus']}"),
              if ((spell['armorBonus'] ?? 0) > 0)
                Text("Armure +${spell['armorBonus']}"),
            ],
            const SizedBox(height: 12),
            if (spell == null || spell['augmentable'] == true)
              TextFormField(
                initialValue: amount.toString(),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: spell == null ? 'Points' : 'Psyché supplémentaire',
                ),
                onChanged: (s) =>
                    setState(() => amount = int.tryParse(s) ?? -1),
              ),
            if (spell == null && widget.action == 'Dégâts')
              CheckboxListTile(
                title: const Text('Ignorer l’armure'),
                value: piercing,
                onChanged: (v) => setState(() => piercing = v!),
              ),
            if (spell != null)
              Text(canPay ? 'Coût • $price PSY' : 'Psyché insuffisante'),
            FilledButton(
              onPressed:
                  !canPay ||
                      amount < (spell == null ? 1 : 0) ||
                      context.roster.busy
                  ? null
                  : () async {
                      final result = switch (widget.action) {
                        _ when spell != null => hero.cast(spell, amount),
                        'Dégâts' => hero.damage(amount, piercing: piercing),
                        'Soins' => hero.change('pv', amount),
                        _ => hero.patch({
                          'pv': {
                            ...hero.data['pv'] as Json,
                            'bonus': hero.data['pv']['bonus'] + amount,
                          },
                        }),
                      };
                      if (await context.persist(result) && context.mounted) {
                        Navigator.pop(context);
                      }
                    },
              child: Text(spell == null ? 'Appliquer' : 'Lancer'),
            ),
          ],
        ),
      ),
    );
  }
}
