import 'dart:typed_data';

/// Web has no file system paths; images travel as data URIs instead.
Future<Uint8List?> readFileBytesIfExists(String path) async => null;
