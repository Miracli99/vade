import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kReleaseMode;

import 'dart:typed_data';

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import 'manifest.dart';

class UpdateService {
  static const channel = String.fromEnvironment(
    'FLUTTER_UPDATE_MANIFEST',
    defaultValue: kReleaseMode
        ? 'https://miracli99.github.io/vade/app-update.json'
        : '',
  );
  Future<HttpClientResponse> _get(HttpClient client, Uri uri) async {
    final request = await client.getUrl(uri);
    final response = await request.close().timeout(const Duration(seconds: 12));
    if (response.statusCode != 200 ||
        response.redirects.any((e) => e.location.scheme == 'http')) {
      throw const HttpException('Téléchargement refusé');
    }
    return response;
  }

  Future<UpdateManifest?> check(String current) async {
    final url = UpdateManifest.secure(channel);
    if (url == null) {
      return null;
    }
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final response = await _get(client, url);
      final bytes = BytesBuilder();
      await for (final chunk in response.timeout(const Duration(seconds: 10))) {
        bytes.add(chunk);
        if (bytes.length > 262144) {
          throw const FormatException('Manifest trop volumineux');
        }
      }
      final result = UpdateManifest.parse(
        jsonDecode(utf8.decode(bytes.takeBytes())),
      );
      if (result == null) {
        throw const FormatException('Manifest incorrect');
      }
      return result.newerThan(current) ? result : null;
    } finally {
      client.close(force: true);
    }
  }

  Future<void> install(UpdateManifest release) async {
    final client = HttpClient();
    try {
      final temp = await getTemporaryDirectory();
      final file = File('${temp.path}/vade-${release.version}.apk');
      final response = await _get(client, release.apk);
      await response
          .timeout(const Duration(seconds: 30))
          .pipe(file.openWrite());
      final result = await OpenFilex.open(
        file.path,
        type: 'application/vnd.android.package-archive',
      );
      if (result.type != ResultType.done) {
        throw StateError(result.message);
      }
    } finally {
      client.close(force: true);
    }
  }
}
