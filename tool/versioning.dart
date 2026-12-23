import 'dart:io';

int versionCode(String version) {
  if (!RegExp(r'^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$')
      .hasMatch(version)) {
    throw FormatException(version);
  }
  final [a, b, c] = version.split('.').map(int.parse).toList();
  if (a > 21 || b > 999 || c > 999) throw FormatException(version);
  final code = a * 100000000 + b * 100000 + c * 100;
  if (code > 2100000000 || code == 0) throw FormatException(version);
  return code;
}

String nextVersion(String current, String bump) {
  final [a, b, c] = current.split('.').map(int.parse).toList();
  final result = switch (bump) {
    'patch' => '$a.$b.${c + 1}',
    'minor' => '$a.${b + 1}.0',
    'major' => '${a + 1}.0.0',
    _ => bump,
  };
  if (versionCode(result) <= versionCode(current)) throw ArgumentError(bump);
  return result;
}

String checkVersion(String spec, [String? tag]) {
  final line = spec
      .split('\n')
      .singleWhere((l) => l.startsWith('version: '))
      .trim();
  final version = line.substring(9).split('+').first;
  if (line != 'version: $version+${versionCode(version)}' ||
      tag != null && tag != 'v$version') {
    throw StateError('Version, code Android ou tag incohérent ($line, $tag)');
  }
  return version;
}

String readVersion([String? tag]) =>
    checkVersion(File('pubspec.yaml').readAsStringSync(), tag);
