import 'dart:convert';
import 'dart:io';

import 'versioning.dart';
import 'changelog.dart';

Map<String, Object> manifest(String version, String repository, String body) {
  final url = 'https://github.com/$repository/releases';
  final items = highlights(body);
  return {
    'schemaVersion': 2,
    'version': version,
    'versionCode': versionCode(version),
    'apkUrl': '$url/download/v$version/vade-retro-$version.apk',
    'releaseUrl': '$url/tag/v$version',
    'highlights': items,
    'notes': items.map((s) => '- $s').join('\n'),
    'publishedAt': DateTime.now().toUtc().toIso8601String(),
  };
}

void main(List<String> args) {
  final [tag, repository] = args;
  final version = readVersion(tag);
  final body = section(File('CHANGELOG.md').readAsStringSync(), version);
  Directory('build/pages').createSync(recursive: true);
  File('build/notes.md').writeAsStringSync('$body\n');
  File('build/pages/app-update.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ')
        .convert(manifest(version, repository, body)),
  );
}
