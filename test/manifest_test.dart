import 'package:flutter_test/flutter_test.dart';
import 'package:vade_retro/features/updates/manifest.dart';

void main() {
  const data = {'version': '1.10.0', 'apkUrl': 'https://example.org/app.apk'};
  test('legacy notes and empty changelog', () {
    expect(UpdateManifest.parse(data)!.highlights, isEmpty);
    final legacy = UpdateManifest.parse({...data, 'notes': '- Un\n• Deux'})!;
    expect(legacy.schemaVersion, 1);
    expect(legacy.highlights, ['Un', 'Deux']);
    expect(legacy.newerThan('1.9.9'), isTrue);
  });
  test('schema 2 limits highlights and rejects invalid links', () {
    final current = UpdateManifest.parse({
      ...data,
      'schemaVersion': 2,
      'highlights': ['a', 'b', 'c', 'd', 'e', 'f'],
    })!;
    expect(current.schemaVersion, 2);
    expect(current.highlights, hasLength(5));
    expect(current.newerThan('1.10.0'), isFalse);
    expect(
      UpdateManifest.parse({...data, 'apkUrl': 'file:///tmp/app.apk'}),
      isNull,
    );
  });
}
