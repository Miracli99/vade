import 'package:file_picker/file_picker.dart';

import '../characters/hero_sheet.dart';
import 'archive_service.dart';

class FileTransfer {
  final ArchiveService archive;
  FileTransfer(this.archive);
  Future<List<HeroSheet>> importFiles() async {
    final files = await FilePicker.pickFiles();
    final result = <HeroSheet>[];
    for (final file in files) {
      if ((await file.length() ?? 0) > ArchiveService.limit) {
        throw const FormatException('Fichier supérieur à 100 Mo');
      }
      result.addAll(await archive.decode(await file.readAsBytes()));
    }
    return result;
  }

  Future<bool> exportFile(HeroSheet hero) async {
    final bytes = await archive.encode([hero]);
    return await FilePicker.saveFile(
          fileName:
              "Vade-${hero.name.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '-')}.zip",
          bytes: bytes,
          mimeType: 'application/zip',
        ) !=
        null;
  }
}
