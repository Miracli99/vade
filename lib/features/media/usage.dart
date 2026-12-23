import '../characters/hero_sheet.dart';

typedef Usage = ({int index, String name, String slot});
List<Usage> findUsages(String id, List<HeroSheet> heroes) {
  final result = <Usage>[];
  for (int i = 0; i < heroes.length; i++) {
    final hero = heroes[i];
    void visit(Json item, String slot) {
      if (item['imageId'] == id) {
        result.add((index: i, name: hero.name, slot: slot));
      }
      for (final group in [
        'equipment',
        'spells',
        'inventory',
        'grantedSpells',
      ]) {
        for (final child in rows(item[group])) {
          visit(child, child['name'] ?? slot);
        }
      }
    }

    visit(hero.data, 'Portrait');
  }
  return result;
}
