import 'dart:math';

import 'hero_sheet.dart';

extension Combat on HeroSheet {
  List<Json> get powers => [
    ...items('spells'),
    for (final item in items('equipment')) ...rows(item['grantedSpells']),
  ];
  Set<String> get active => Set<String>.from(data['activeSpellIds'] ?? []);
  int status(String key) =>
      items('statusEffects')
          .where((e) => e['active'] == true)
          .fold<int>(0, (sum, e) => sum + ((e['bonuses']?[key] ?? 0) as int));
  int bonus(Iterable<Json> items, String key) =>
      items.fold<int>(0, (sum, item) => sum + max<int>(0, item[key] ?? 0));
  Iterable<Json> get enabled => powers.where((s) => active.contains(s['id']));
  int get armorBonus =>
      data['armor']['bonus'] +
      bonus(items('equipment'), 'armorBonus') +
      bonus(enabled, 'armorBonus') +
      status('armorBonus');
  int get attack =>
      number('attackBonus') +
      bonus(enabled, 'damageBonus') +
      status('attackBonus');
  int get shield => max<int>(0, data['pv']['bonus'] + status('shieldBonus'));
  int capacity(String key) => max<int>(
    0,
    data[key]['max'] +
        (key == 'armor'
            ? armorBonus
            : key == 'pv'
            ? status('pvBonus')
            : 0),
  );
  int current(String key) =>
      (data[key]['current'] + (key == 'armor' ? armorBonus : 0)).clamp(
        0,
        capacity(key),
      );
  HeroSheet damage(int amount, {bool piercing = false}) {
    final absorbed = min<int>(
      data['pv']['bonus'] + max(0, status('shieldBonus')),
      max(0, amount),
    );
    final lost = max(0, amount - absorbed - (piercing ? 0 : current('armor')));
    return patch({
      'pv': {
        ...data['pv'] as Json,
        'bonus': max<int>(0, data['pv']['bonus'] - absorbed),
        'current': max<int>(0, data['pv']['current'] - lost),
      },
    });
  }

  int cost(Json spell, int extra) =>
      max<int>(
        0,
        spell['basePsyCost'] -
            (spell['reducible'] == true && data['stance'] == 'focus' ? 1 : 0),
      ) +
      (spell['augmentable'] == true ? max(0, extra) : 0);
  HeroSheet cast(Json spell, int extra) {
    final price = cost(spell, extra);
    if (price > current('psy')) {
      throw StateError('Psyché insuffisante');
    }
    return change(
      'psy',
      -price,
    ).patch({'activeSpellIds': (active..add(spell['id'])).toList()});
  }

  HeroSheet updateItem(String group, Json item) => patch({
    group: [
      for (final old in items(group))
        if (old['id'] == item['id']) item else old,
    ],
  });
  HeroSheet duration(Json effect, int step) {
    final turns = max<int>(0, effect['durationTurns'] + step);
    return updateItem('statusEffects', {
      ...effect,
      'durationTurns': turns,
      if (turns == 0) 'active': false,
    });
  }
}
