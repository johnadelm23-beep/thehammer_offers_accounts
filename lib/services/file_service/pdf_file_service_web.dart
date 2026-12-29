import 'dart:js_interop';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:thehammer_docs/core/utils/arabic_formatters.dart';
import 'package:thehammer_docs/services/document_generator/fire_pump_pdf_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service_backend.dart';
import 'package:web/web.dart' as web;

PdfFileServiceBackend createPdfFileServiceBackend({
  Future<dynamic> Function()? documentsDirectoryProvider,
  Future<dynamic> Function()? tempDirectoryProvider,
}) {
  return WebPdfFileServiceBackend();
}

class _StoredPdf {
  const _StoredPdf(this.bytes, this.fileName);

  final Uint8List bytes;
  final String fileName;
}

/// Web backend: no file system. Saved documents keep only their payload
/// in the browser database and the PDF is regenerated on demand; bytes
/// handed to open/share live in memory under a pseudo-path.
class WebPdfFileServiceBackend implements PdfFileServiceBackend {
  final Map<String, _StoredPdf> _stored = {};
  int _counter = 0;

  String _fileNameFor(String projectName) =>
      '${ArabicFormatters.sanitizeFileName(projectName)}.pdf';

  @override
  Future<String> savePdf({
    required Uint8List bytes,
    required String projectName,
  }) async {
    // Nothing to persist: history stores the payload and regenerates.
    return '';
  }

  @override
  Future<String> writeTemporaryPdf({
    required Uint8List bytes,
    required String projectName,
  }) async {
    final fileName = _fileNameFor(projectName);
    final key = 'web-pdf://${_counter++}/$fileName';
    _stored[key] = _StoredPdf(bytes, fileName);
    return key;
  }

  @override
  Future<bool> fileExists(String path) async => _stored.containsKey(path);

  @override
  Future<Uint8List?> readPdfBytes(String path) async => _stored[path]?.bytes;

  @override
  Future<int> pdfFileSize(String path) async =>
      _stored[path]?.bytes.length ?? 0;

  @override
  Future<String> copyIdImage({
    required String sourcePath,
    required String prefix,
  }) async {
    // Picked images arrive as inline data URIs on web; they are already
    // persistable as-is in settings / document payloads.
    return sourcePath;
  }

  @override
  Future<void> deleteOwnedAppFile(String path) async {
    _stored.remove(path);
  }

  @override
  Future<void> deleteOwnedFile(String pdfPath) async {
    _stored.remove(pdfPath);
  }

  @override
  Future<void> sharePdfFile({
    required String filePath,
    required String title,
  }) async {
    final stored = _stored[filePath];
    if (stored == null) {
      throw StateError('PDF bytes are no longer available: $filePath');
    }
    await _shareOrDownload(stored.bytes, stored.fileName, title);
  }

  @override
  Future<void> sharePdfBytes({
    required Uint8List bytes,
    required String projectName,
    required String title,
  }) async {
    await _shareOrDownload(bytes, _fileNameFor(projectName), title);
  }

  /// iOS Safari supports sharing files through the Web Share API (the
  /// native share sheet); everywhere else this falls back to a download.
  Future<void> _shareOrDownload(
    Uint8List bytes,
    String fileName,
    String title,
  ) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(bytes, name: fileName, mimeType: 'application/pdf'),
          ],
          subject: title,
        ),
      );
    } catch (_) {
      _download(bytes, fileName);
    }
  }

  void _download(Uint8List bytes, String fileName) {
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'application/pdf'),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = fileName;
    web.document.body?.appendChild(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(url);
  }

  @override
  Future<void> printPdfBytes({
    required Uint8List bytes,
    required String projectName,
    PdfPageFormat? pageFormat,
  }) async {
    final jobName = ArabicFormatters.sanitizeFileName(projectName);
    await Printing.layoutPdf(
      name: jobName,
      format: pageFormat ?? FirePumpPdfGenerator.pageFormat,
      onLayout: (_) async => bytes,
    );
  }

  @override
  Future<PdfOpenResult> openPdfFile(String filePath) async {
    final stored = _stored[filePath];
    if (stored == null) {
      return const PdfOpenResult(PdfOpenResultType.error, 'missing bytes');
    }
    return _openInBrowser(stored.bytes, stored.fileName);
  }

  @override
  Future<PdfOpenResult> openPdfBytes({
    required Uint8List bytes,
    required String projectName,
  }) async {
    return _openInBrowser(bytes, _fileNameFor(projectName));
  }

  PdfOpenResult _openInBrowser(Uint8List bytes, String fileName) {
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'application/pdf'),
    );
    final url = web.URL.createObjectURL(blob);
    final opened = web.window.open(url, '_blank');
    if (opened == null) {
      // Popup blocked (common on iOS Safari after async work): download.
      _download(bytes, fileName);
    }
    return const PdfOpenResult(PdfOpenResultType.done);
  }
}
