String section(String text, String version) {
  final lines = text.replaceAll('\r', '').split('\n');
  final start = lines.indexWhere((l) => l.startsWith('## [$version]'));
  if (start < 0) throw StateError('Section absente pour $version');
  final body = lines
      .skip(start + 1)
      .takeWhile((l) => !l.startsWith('## '))
      .join('\n')
      .trim();
  if (highlights(body).isEmpty) throw StateError('Section vide pour $version');
  return body;
}

List<String> highlights(String body) =>
    RegExp(r'^[ \t]*-[ \t]+(.+)$', multiLine: true)
        .allMatches(body)
        .map((m) => m[1]!.trim())
        .where((s) => s.isNotEmpty)
        .take(5)
        .toList();

String promote(String text, String version, String date) {
  section(text, 'Unreleased');
  if (text.contains('## [$version]')) throw StateError('Version déjà publiée');
  return text.replaceFirst('## [Unreleased]', '''## [Unreleased]

### Nouveautés

### Améliorations

### Corrections

## [$version] - $date''');
}
