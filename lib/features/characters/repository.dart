import 'hero_sheet.dart';
export 'hero_sheet.dart';

abstract interface class CharacterRepository {
  Future<List<HeroSheet>> load();
  Future<void> save(HeroSheet sheet);
  Future<void> remove(String id);
  Future<void> merge(List<HeroSheet> sheets);
}
