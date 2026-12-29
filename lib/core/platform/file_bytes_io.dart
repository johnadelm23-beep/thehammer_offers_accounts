import 'dart:io';
import 'dart:typed_data';

/// Reads [path] when it is a real file on this platform, else null.
Future<Uint8List?> readFileBytesIfExists(String path) async {
  if (path.trim().isEmpty) return null;
  final file = File(path);
  if (await file.exists()) {
    return file.readAsBytes();
  }
  return null;
}
