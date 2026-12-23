import '../characters/hero_sheet.dart';

class UpdateManifest {
  final String version;
  final Uri apk;
  final Uri? details;
  final List<String> highlights;
  final int schemaVersion;
  UpdateManifest._(
    this.version,
    this.apk,
    this.details,
    this.highlights,
    this.schemaVersion,
  );
  static Uri? secure(Object? raw) {
    if (raw is! String) {
      return null;
    }
    final uri = Uri.tryParse(raw);
    return uri != null &&
            uri.scheme == 'https' &&
            uri.host.isNotEmpty &&
            uri.userInfo.isEmpty
        ? uri
        : null;
  }

  static UpdateManifest? parse(Json data) {
    final version = data['version'];
    final apk = secure(data['apkUrl']);
    if (version is! String ||
        !RegExp(r'^\d+\.\d+\.\d+$').hasMatch(version) ||
        apk == null) {
      return null;
    }
    final raw = data['highlights'];
    final lines = raw is List
        ? raw.whereType<String>()
        : data['notes'] is String
        ? (data['notes'] as String).split('\n')
        : <String>[];
    return UpdateManifest._(
      version,
      apk,
      secure(data['releaseUrl']),
      lines
          .map((s) => s.replaceFirst(RegExp(r'^\s*[-*•]\s*'), '').trim())
          .where((s) => s.isNotEmpty)
          .take(5)
          .toList(),
      data['schemaVersion'] == 2 ? 2 : 1,
    );
  }

  bool newerThan(String current) {
    final local = current.split('.').map(int.parse).toList();
    final remote = version.split('.').map(int.parse).toList();
    for (int i = 0; i < 3; i++) {
      if (remote[i] != local[i]) {
        return remote[i] > local[i];
      }
    }
    return false;
  }
}
