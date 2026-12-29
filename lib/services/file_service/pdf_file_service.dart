import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service_backend.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service_stub.dart'
    if (dart.library.io) 'package:thehammer_docs/services/file_service/pdf_file_service_io.dart'
    if (dart.library.js_interop) 'package:thehammer_docs/services/file_service/pdf_file_service_web.dart'
    as impl;

export 'package:thehammer_docs/services/file_service/pdf_file_service_backend.dart'
    show PdfOpenResult, PdfOpenResultType;

/// Saving, sharing, printing and opening generated PDFs.
///
/// Mobile/desktop write real files in app storage; web keeps bytes in
/// memory and uses the browser share sheet / download instead. On web
/// [savePdf] returns '' — document history stores the payload and the
/// PDF is regenerated from it on demand.
class PdfFileService {
  PdfFileService({
    Future<dynamic> Function()? documentsDirectoryProvider,
    Future<dynamic> Function()? tempDirectoryProvider,
    PdfFileServiceBackend? backend,
  }) : _backend =
           backend ??
           impl.createPdfFileServiceBackend(
             documentsDirectoryProvider: documentsDirectoryProvider,
             tempDirectoryProvider: tempDirectoryProvider,
           );

  final PdfFileServiceBackend _backend;

  Future<String> savePdf({
    required Uint8List bytes,
    required String projectName,
  }) => _backend.savePdf(bytes: bytes, projectName: projectName);

  Future<String> writeTemporaryPdf({
    required Uint8List bytes,
    required String projectName,
  }) => _backend.writeTemporaryPdf(bytes: bytes, projectName: projectName);

  Future<bool> fileExists(String path) => _backend.fileExists(path);

  Future<Uint8List?> readPdfBytes(String path) => _backend.readPdfBytes(path);

  Future<int> pdfFileSize(String path) => _backend.pdfFileSize(path);

  Future<String> copyIdImage({
    required String sourcePath,
    required String prefix,
  }) => _backend.copyIdImage(sourcePath: sourcePath, prefix: prefix);

  Future<void> deleteOwnedAppFile(String path) =>
      _backend.deleteOwnedAppFile(path);

  Future<void> deleteOwnedFile(String pdfPath) =>
      _backend.deleteOwnedFile(pdfPath);

  Future<void> sharePdfFile({
    required String filePath,
    required String title,
  }) => _backend.sharePdfFile(filePath: filePath, title: title);

  Future<void> sharePdfBytes({
    required Uint8List bytes,
    required String projectName,
    required String title,
  }) => _backend.sharePdfBytes(
    bytes: bytes,
    projectName: projectName,
    title: title,
  );

  Future<void> printPdfBytes({
    required Uint8List bytes,
    required String projectName,
    PdfPageFormat? pageFormat,
  }) => _backend.printPdfBytes(
    bytes: bytes,
    projectName: projectName,
    pageFormat: pageFormat,
  );

  Future<PdfOpenResult> openPdfFile(String filePath) =>
      _backend.openPdfFile(filePath);

  Future<PdfOpenResult> openPdfBytes({
    required Uint8List bytes,
    required String projectName,
  }) => _backend.openPdfBytes(bytes: bytes, projectName: projectName);
}
