import 'dart:convert';

import 'package:uuid/uuid.dart';

import 'hero_sheet.dart';

Json copyJson(Json source) => jsonDecode(jsonEncode(source));
String newId() => const Uuid().v4();
HeroSheet createHero(Json option, String name) => HeroSheet({
  'id': newId(),
  'name': name,
  'bio': '',
  'level': 1,
  'rank': '5',
  'attackBonus': 0,
  'advantagePoints': 0,
  'disadvantagePoints': 0,
  'stance': 'focus',
  'activeSpellIds': <String>[],
  'inventory': <Json>[],
  ...copyJson(option['template']),
});
