import '../features/characters/hero_sheet.dart';
import '../features/media/media_repository.dart';

class Content {
  final Json data;
  final MediaRepository media;
  Content(this.data, this.media);
  List<Json> get classes => rows(data['classes']);
  List<Json> get history => rows(data['history']);
  Json get themes => data['themes'];
}
