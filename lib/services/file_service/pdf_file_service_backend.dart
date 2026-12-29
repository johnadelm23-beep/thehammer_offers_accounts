import 'dart:typed_data';

import 'package:pdf/pdf.dart';

enum PdfOpenResultType { done, error }

class PdfOpenResult {
  const PdfOpenResult(this.type, [this.message = '']);

  final PdfOpenResultType type;
  final String message;
}

/// Platform backend for [PdfFileService]: real files on mobile/desktop,
/// in-memory bytes + browser download/share on web.
abstract class PdfFileServiceBackend {
  /// Persists [bytes] and returns its path. On web there is no file
  /// system, so this returns '' and the PDF is regenerated from the
  /// saved document payload whenever it is needed again.
  Future<String> savePdf({
    required Uint8List bytes,
    required String projectName,
  });

  /// Returns a path (or web pseudo-path) that [openPdfFile]/[sharePdfFile]
  /// can use for these exact bytes.
  Future<String> writeTemporaryPdf({
    required Uint8List bytes,
    required String projectName,
  });

  Future<bool> fileExists(String path);

  Future<Uint8List?> readPdfBytes(String path);

  Future<int> pdfFileSize(String path);

  /// Copies a picked ID-card image into app storage (mobile) or returns
  /// the inline data URI unchanged (web).
  Future<String> copyIdImage({
    required String sourcePath,
    required String prefix,
  });

  Future<void> deleteOwnedAppFile(String path);

  Future<void> deleteOwnedFile(String pdfPath);

  Future<void> sharePdfFile({required String filePath, required String title});

  Future<void> sharePdfBytes({
    required Uint8List bytes,
    required String projectName,
    required String title,
  });

  Future<void> printPdfBytes({
    required Uint8List bytes,
    required String projectName,
    PdfPageFormat? pageFormat,
  });

  Future<PdfOpenResult> openPdfFile(String filePath);

  Future<PdfOpenResult> openPdfBytes({
    required Uint8List bytes,
    required String projectName,
  });
}
