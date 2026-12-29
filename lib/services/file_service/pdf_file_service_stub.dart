import 'package:thehammer_docs/services/file_service/pdf_file_service_backend.dart';

PdfFileServiceBackend createPdfFileServiceBackend({
  Future<dynamic> Function()? documentsDirectoryProvider,
  Future<dynamic> Function()? tempDirectoryProvider,
}) {
  throw UnsupportedError('No PdfFileService backend for this platform');
}
