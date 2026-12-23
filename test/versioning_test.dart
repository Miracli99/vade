import 'package:flutter_test/flutter_test.dart';
import 'package:vade_retro/features/updates/manifest.dart';

import '../tool/changelog.dart';
import '../tool/manifest.dart';
import '../tool/versioning.dart';

void main() {
  test('Android preserves the version sequence', () {
    expect(versionCode('0.2.13'), 201300);
    expect(versionCode('1.2.3'), 100200300);
    expect(nextVersion('0.2.13', 'patch'), '0.2.14');
    expect(nextVersion('0.2.13', 'minor'), '0.3.0');
    expect(nextVersion('0.2.13', 'major'), '1.0.0');
    for (final invalid in ['0.02.1', '0.1000.0', '21.1.0', '1.0.0-beta']) {
      expect(() => versionCode(invalid), throwsFormatException);
    }
    expect(() => nextVersion('1.0.0', '0.2.0'), throwsArgumentError);
    expect(
      () => checkVersion('version: 0.2.13+201300', 'v0.2.14'),
      throwsStateError,
    );
    expect(() => checkVersion('version: 0.2.13+201301'), throwsStateError);
  });
  test('release notes and compatibility', () {
    final log = promote(
      '## [Unreleased]\n### Test\n- a\n- b\n- c\n- d\n- e\n- f\n## [0.2.12]\n- old',
      '0.2.13',
      '2026-09-30',
    );
    expect(() => section(log, 'Unreleased'), throwsStateError);
    final body = section(log, '0.2.13');
    expect(body, isNot(contains('old')));
    final json = manifest('0.2.13', 'miracli99/vade', body);
    expect(json['notes'], '- a\n- b\n- c\n- d\n- e');
    expect(UpdateManifest.parse(json)!.highlights.length, 5);
    expect(
      UpdateManifest.parse(
        json
          ..remove('highlights')
          ..remove('schemaVersion'),
      )!.highlights.length,
      5,
    );
    expect(UpdateManifest.parse(json..remove('notes'))!.highlights, isEmpty);
  });
}
