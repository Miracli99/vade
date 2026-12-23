import '../characters/hero_sheet.dart';

HeroSheet validate(Json data) {
  void check(bool condition) {
    if (!condition) {
      throw const FormatException('Fiche incomplète ou invalide');
    }
  }

  for (final key in ['id', 'name', 'archetype']) {
    check(data[key] is String && data[key].trim().isNotEmpty);
  }
  check(['focus', 'combat', 'defensif'].contains(data['stance']));
  check(data['stats'] is Json);
  void checkFields(Json item) {
    for (final key in [
      'imageId',
      'name',
      'label',
      'bio',
      'description',
      'notes',
      'specialization',
      'source',
      'theme',
      'category',
      'type',
    ]) {
      check(item[key] == null || item[key] is String);
    }
    for (final key in [
      'attackBonus',
      'damageBonus',
      'armorBonus',
      'pvBonus',
      'shieldBonus',
      'durationTurns',
      'quantity',
      'value',
      'level',
    ]) {
      check(item[key] == null || item[key] is int);
    }
    for (final key in ['activeEffects', 'passiveEffects', 'grantedSpells']) {
      if (item[key] != null) {
        for (final child in rows(item[key])) {
          checkFields(child);
        }
      }
    }
    if (item['tags'] != null) {
      check(item['tags'] is List);
    }
  }

  checkFields(data);
  if (data['rank'] != null) {
    data['rank'] = data['rank'].toString();
  }
  for (final key in ['pv', 'psy', 'armor']) {
    final Json pool = data[key];
    pool['bonus'] ??= 0;
    for (final n in ['current', 'max', 'bonus']) {
      check(pool[n] is int && pool[n] >= 0);
    }
  }
  for (final key in [
    'skills',
    'equipment',
    'spells',
    'activeSpellIds',
    'inventory',
    'resistances',
    'statusEffects',
  ]) {
    check(data[key] is List);
    if (key == 'activeSpellIds') {
      check((data[key] as List).every((e) => e is String));
      continue;
    }
    for (final item in rows(data[key])) {
      check(
        item['id'] is String &&
            item[key == 'resistances' ? 'label' : 'name'] is String,
      );
      checkFields(item);
      if (item['bonuses'] != null) {
        checkFields(item['bonuses']);
      }
      if (key == 'equipment' && item['grantedSpell'] is Json) {
        final list = rows(item['grantedSpells']).toList();
        final Json old = item.remove('grantedSpell');
        if (!list.any((s) => s['id'] == old['id'])) {
          list.add(old);
        }
        item['grantedSpells'] = list;
      }
    }
  }
  for (final key in ['attackBonus', 'advantagePoints', 'disadvantagePoints']) {
    data[key] ??= 0;
    check(data[key] is int);
  }
  for (final spell in [
    ...rows(data['spells']),
    for (final gear in rows(data['equipment'])) ...rows(gear['grantedSpells']),
  ]) {
    check(
      spell['basePsyCost'] is int &&
          spell['name'] is String &&
          spell['id'] is String,
    );
    spell['augmentable'] ??= spell['scaling'] != null;
  }
  return HeroSheet(data);
}
