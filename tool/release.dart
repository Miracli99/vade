import 'dart:io';

import 'versioning.dart';
import 'changelog.dart';

String run(String command, List<String> args) {
  final result = Process.runSync(
    command,
    args,
    runInShell: Platform.isWindows && command == 'flutter',
  );
  if (result.exitCode != 0) {
    throw ProcessException(
      command,
      args,
      '${result.stdout}\n${result.stderr}',
      result.exitCode,
    );
  }
  return result.stdout as String;
}

void main(List<String> args) {
  final current = readVersion();
  final version = nextVersion(current, args.single);
  final status = run('git', ['status', '--porcelain']);
  if (status
      .split('\n')
      .any(
        (l) => l.isNotEmpty && !RegExp(r'^.. CHANGELOG\.md\r?$').hasMatch(l),
      )) {
    throw StateError('Dépôt non propre');
  }
  if (run('git', ['tag', '--list', 'v$version']).trim().isNotEmpty) {
    throw StateError('Tag existant');
  }
  final spec = File('pubspec.yaml'), log = File('CHANGELOG.md');
  final original = spec.readAsStringSync(), history = log.readAsStringSync();
  final updated = promote(
    history,
    version,
    DateTime.now().toUtc().toIso8601String().split('T').first,
  );
  try {
    spec.writeAsStringSync(
      original.replaceFirst(
        'version: $current+${versionCode(current)}',
        'version: $version+${versionCode(version)}',
      ),
    );
    log.writeAsStringSync(updated);
    run(Platform.resolvedExecutable, [
      'run',
      'tool/version_check.dart',
      'v$version',
    ]);
    run('flutter', ['analyze']);
    run('flutter', ['test']);
    run('git', [
      'commit',
      '-m',
      'Release v$version',
      '--',
      spec.path,
      log.path,
    ]);
  } catch (_) {
    spec.writeAsStringSync(original);
    log.writeAsStringSync(history);
    rethrow;
  }
  run('git', ['tag', '-a', 'v$version', '-m', 'Vade Retro $version']);
  stdout.writeln('Tag local v$version créé.');
}
