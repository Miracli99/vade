typedef Json = Map<String, dynamic>;
List<Json> rows(dynamic value) => ((value ?? const []) as List).cast<Json>();

class HeroSheet {
  final Json data;
  HeroSheet(this.data);
  String get name => data['name'];
  String get id => data['id'];
  HeroSheet patch(Json fields) => HeroSheet({...data, ...fields});
  List<Json> items(String key) => rows(data[key]);
  int number(String key) => data[key] ?? 0;
  HeroSheet change(String key, int step) {
    final Json pool = data[key];
    final int current = pool['current'];
    final int max = pool['max'];
    return HeroSheet({
      ...data,
      key: {...pool, 'current': (current + step).clamp(0, max)},
    });
  }
}
