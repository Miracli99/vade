import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vade_retro/features/characters/hero_sheet.dart';
import 'package:vade_retro/features/characters/templates.dart';

import 'package:vade_retro/features/characters/combat.dart';
import 'package:vade_retro/features/transfer/validate.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Json data;
  setUp(() async {
    data = jsonDecode(await rootBundle.loadString('assets/content.json'));
  });
  test('all seven archetypes are independent', () {
    final options = rows(data['classes']);
    expect(options, hasLength(7));
    for (final option in options) {
      final hero = createHero(option, 'A');
      validate(hero.data);
      final other = createHero(option, 'B');
      expect(hero.id, isNot(other.id));
      expect(identical(hero.data['pv'], other.data['pv']), isFalse);
    }
  });
  test('shield then armor then life, piercing bypasses armor', () {
    final hero = createHero(rows(data['classes']).last, 'A').patch({
      'pv': {'current': 10, 'max': 10, 'bonus': 2},
      'armor': {'current': 3, 'max': 3, 'bonus': 0},
    });
    expect(hero.damage(7).current('pv'), 8);
    expect(hero.damage(7, piercing: true).current('pv'), 5);
    expect(hero.damage(7).shield, 0);
    expect(hero.shield, 2);
  });
  test('focus and extra cost, gear bonuses and expiry', () {
    final spell = {
      'id': 'ice',
      'basePsyCost': 3,
      'reducible': true,
      'augmentable': true,
      'damageBonus': 3,
    };
    final effect = {
      'id': 'buff',
      'durationTurns': 1,
      'active': true,
      'bonuses': {'attackBonus': 2},
    };
    final hero = createHero(rows(data['classes']).last, 'A').patch({
      'equipment': [
        {
          'grantedSpells': [spell],
        },
      ],
      'statusEffects': [effect],
    });
    final result = hero.cast(spell, 1);
    expect(result.current('psy'), 2);
    expect(result.attack, 5);
    expect(result.duration(effect, -1).attack, 3);
    expect(() => result.cast(spell, 3), throwsStateError);
  });
}
