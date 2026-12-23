import '../characters/hero_sheet.dart';
import '../characters/templates.dart';

const groups = {
  'skills': 'Compétences',
  'spells': 'Dons',
  'equipment': 'Équipement',
  'inventory': 'Inventaire',
  'statusEffects': 'États',
  'resistances': 'Affinités',
  'grantedSpells': 'Dons accordés',
  'activeEffects': 'Effets actifs',
  'passiveEffects': 'Effets passifs',
};
const categories = {
  'spells': 'spell',
  'grantedSpells': 'spell',
  'equipment': 'equipment',
  'inventory': 'inventory',
};
String nameKey(String group) =>
    ['resistances', 'activeEffects', 'passiveEffects'].contains(group)
    ? 'label'
    : 'name';
Json newEntry(String group) => {
  'id': newId(),
  'tags': <String>[],
  if (group == 'inventory') 'quantity': 1,
  if (group == 'statusEffects') ...{'active': true, 'durationTurns': null},
  if (group == 'activeEffects' || group == 'passiveEffects')
    'kind': group == 'activeEffects' ? 'active' : 'passive',
  if (categories.containsKey(group)) ...{
    'activeEffects': <Json>[],
    'passiveEffects': <Json>[],
  },
};
