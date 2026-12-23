import 'dart:io';

import 'versioning.dart';
import 'changelog.dart';

void main(List<String> args) {
  final version = readVersion(args.isEmpty ? null : args.single);
  final gradle = File('android/app/build.gradle.kts').readAsStringSync();
  for (final field in ['versionName', 'versionCode']) {
    if (!gradle.contains('$field = flutter.$field')) throw StateError(field);
  }
  if (args.isNotEmpty) {
    section(File('CHANGELOG.md').readAsStringSync(), version);
  }
  stdout.writeln(version);
}
