import 'dart:io';
import 'dart:typed_data';

import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/utils/arabic_formatters.dart';
import 'package:thehammer_docs/services/document_generator/fire_pump_pdf_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service_backend.dart';

PdfFileServiceBackend createPdfFileServiceBackend({
  Future<dynamic> Function()? documentsDirectoryProvider,
  Future<dynamic> Function()? tempDirectoryProvider,
}) {
  return IoPdfFileServiceBackend(
    documentsDirectoryProvider: documentsDirectoryProvider == null
        ? null
        : () async => await documentsDirectoryProvider() as Directory,
    tempDirectoryProvider: tempDirectoryProvider == null
        ? null
        : () async => await tempDirectoryProvider() as Directory,
  );
}

class IoPdfFileServiceBackend implements PdfFileServiceBackend {
  IoPdfFileServiceBackend({
    Future<Directory> Function()? documentsDirectoryProvider,
    Future<Directory> Function()? tempDirectoryProvider,
  }) : _documentsDirectoryProvider =
           documentsDirectoryProvider ?? getApplicationDocumentsDirectory,
       _tempDirectoryProvider = tempDirectoryProvider ?? getTemporaryDirectory;

  final Future<Directory> Function() _documentsDirectoryProvider;
  final Future<Directory> Function() _tempDirectoryProvider;

  Future<Directory> getGeneratedDocsDirectory() async {
    final baseDir = await _documentsDirectoryProvider();
    final docsDir = Directory(
      p.join(baseDir.path, AppConstants.generatedDocsDirName),
    );
    if (!await docsDir.exists()) {
      await docsDir.create(recursive: true);
    }
    return docsDir;
  }

  /// Builds a collision-free filename from [projectName]:
  /// - `<project>.pdf`
  /// - `<project> (2).pdf`, `<project> (3).pdf`, ...
  Future<File> resolveUniquePdfFile(Directory dir, String projectName) async {
    final baseName = ArabicFormatters.sanitizeFileName(projectName);
    var candidate = File(p.join(dir.path, '$baseName.pdf'));
    if (!await candidate.exists()) {
      return candidate;
    }

    var counter = 2;
    while (true) {
      candidate = File(p.join(dir.path, '$baseName ($counter).pdf'));
      if (!await candidate.exists()) {
        return candidate;
      }
      counter++;
    }
  }

  @override
  Future<String> savePdf({
    required Uint8List bytes,
    required String projectName,
  }) async {
    final docsDir = await getGeneratedDocsDirectory();
    final file = await resolveUniquePdfFile(docsDir, projectName);
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  @override
  Future<String> writeTemporaryPdf({
    required Uint8List bytes,
    required String projectName,
  }) async {
    final tempDir = await _tempDirectoryProvider();
    final exportDir = Directory(p.join(tempDir.path, 'preview_exports'));
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }
    final baseName = ArabicFormatters.sanitizeFileName(projectName);
    final file = File(p.join(exportDir.path, '$baseName.pdf'));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  @override
  Future<bool> fileExists(String path) async {
    if (path.trim().isEmpty) return false;
    return File(path).exists();
  }

  @override
  Future<Uint8List?> readPdfBytes(String path) async {
    if (!await fileExists(path)) return null;
    return File(path).readAsBytes();
  }

  @override
  Future<int> pdfFileSize(String path) async {
    if (!await fileExists(path)) return 0;
    return File(path).length();
  }

  /// Directory (inside app documents storage) holding copied ID-card images
  /// picked by the user, so documents can be regenerated later even if the
  /// original gallery file disappears.
  Future<Directory> getIdImagesDirectory() async {
    final baseDir = await _documentsDirectoryProvider();
    final dir = Directory(p.join(baseDir.path, 'id_images'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Copies a picked ID-card image into app storage and returns the new
  /// absolute path. [prefix] distinguishes the owner (`settings_`, `form_`,
  /// `doc_`) so history deletion only removes per-document copies.
  @override
  Future<String> copyIdImage({
    required String sourcePath,
    required String prefix,
  }) async {
    final dir = await getIdImagesDirectory();
    final ext = p.extension(sourcePath).toLowerCase();
    final safeExt = ext.isEmpty ? '.jpg' : ext;
    final name = '${prefix}id_${DateTime.now().microsecondsSinceEpoch}$safeExt';
    final target = File(p.join(dir.path, name));
    await File(sourcePath).copy(target.path);
    return target.path;
  }

  /// Deletes [path] only when it lives inside the app documents directory.
  @override
  Future<void> deleteOwnedAppFile(String path) async {
    if (path.trim().isEmpty) return;
    final baseDir = await _documentsDirectoryProvider();
    final normalizedDir = p.normalize(baseDir.path);
    final normalizedTarget = p.normalize(path);
    if (!p.isWithin(normalizedDir, normalizedTarget)) {
      return;
    }
    final file = File(normalizedTarget);
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<void> deleteOwnedFile(String pdfPath) async {
    if (pdfPath.trim().isEmpty) return;
    final docsDir = await getGeneratedDocsDirectory();
    final normalizedDir = p.normalize(docsDir.path);
    final normalizedTarget = p.normalize(pdfPath);
    if (!p.isWithin(normalizedDir, normalizedTarget)) {
      return;
    }
    final file = File(normalizedTarget);
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<void> sharePdfFile({
    required String filePath,
    required String title,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath, mimeType: 'application/pdf')],
        subject: title,
      ),
    );
  }

  @override
  Future<void> sharePdfBytes({
    required Uint8List bytes,
    required String projectName,
    required String title,
  }) async {
    final tempPath = await writeTemporaryPdf(
      bytes: bytes,
      projectName: projectName,
    );
    await sharePdfFile(filePath: tempPath, title: title);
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
    final result = await OpenFilex.open(filePath, type: 'application/pdf');
    return PdfOpenResult(
      result.type == ResultType.done
          ? PdfOpenResultType.done
          : PdfOpenResultType.error,
      result.message,
    );
  }

  @override
  Future<PdfOpenResult> openPdfBytes({
    required Uint8List bytes,
    required String projectName,
  }) async {
    final path = await writeTemporaryPdf(
      bytes: bytes,
      projectName: projectName,
    );
    return openPdfFile(path);
  }
}
