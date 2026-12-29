import 'dart:convert';
import 'dart:typed_data';

/// Helpers for storing a picked ID-card image inline as a data URI.
///
/// On mobile the image is copied to app storage and referenced by file
/// path. On web there is no file system, so the picked image bytes are
/// stored as a `data:image/...;base64,...` string in the same field
/// (settings value / document payload), which persists in the browser
/// database and survives reloads.
class IdImageData {
  IdImageData._();

  static bool isDataUri(String value) => value.trim().startsWith('data:');

  static String encode(Uint8List bytes, {String mimeType = 'image/jpeg'}) {
    return 'data:$mimeType;base64,${base64Encode(bytes)}';
  }

  static Uint8List? tryDecode(String value) {
    final trimmed = value.trim();
    if (!isDataUri(trimmed)) return null;
    final comma = trimmed.indexOf(',');
    if (comma < 0) return null;
    try {
      return base64Decode(trimmed.substring(comma + 1));
    } catch (_) {
      return null;
    }
  }
}
