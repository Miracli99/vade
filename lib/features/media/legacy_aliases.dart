import '../characters/repository.dart';
import 'media_repository.dart';

Future<void> migrateAliases(
  MediaRepository media,
  CharacterRepository repo,
  List<HeroSheet> heroes,
) async {
  final aliases = {
    for (final item in media.catalog.values)
      if (item['file'] != null) item['file']: item['id'],
    for (final item in media.catalog.values)
      if (item['file'] case String file) file.replaceAll('/', '_'): item['id'],
  };
  for (final hero in heroes) {
    bool changed = false;
    void migrate(Object? value) {
      if (value is List) {
        value.forEach(migrate);
      }
      if (value is Json) {
        if (aliases.containsKey(value['imageId'])) {
          value['imageId'] = aliases[value['imageId']];
          changed = true;
        }
        value.values.forEach(migrate);
      }
    }

    migrate(hero.data);
    if (changed) {
      await repo.save(hero);
    }
  }
}
