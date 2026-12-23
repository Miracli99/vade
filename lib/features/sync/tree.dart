import 'dart:typed_data';

abstract interface class Tree {
  Future<Uint8List?> read(String path);
  Future<void> write(String path, Uint8List bytes);

  /// Newest first so recovery prefers the most recent verified snapshot.
  Future<List<String>> list(String path);
  Future<void> remove(String path);
}
