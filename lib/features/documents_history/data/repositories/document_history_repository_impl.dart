import 'package:thehammer_docs/features/documents_history/data/datasources/document_history_local_datasource.dart';
import 'package:thehammer_docs/features/documents_history/data/models/document_record_model.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:path/path.dart' as p;
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

class DocumentHistoryRepositoryImpl implements DocumentHistoryRepository {
  DocumentHistoryRepositoryImpl({
    required this._localDataSource,
    required this._fileService,
  });

  final DocumentHistoryLocalDataSource _localDataSource;
  final PdfFileService _fileService;

  @override
  Future<void> saveDocument(DocumentRecord record) {
    return _localDataSource.insertOrReplace(
      DocumentRecordModel.fromEntity(record),
    );
  }

  @override
  Future<List<DocumentRecord>> getDocuments({
    String query = '',
    DocumentDateFilter dateFilter = DocumentDateFilter.all,
  }) {
    return _localDataSource.queryDocuments(
      query: query,
      dateFilter: dateFilter,
    );
  }

  @override
  Future<List<DocumentRecord>> getRecentDocuments({int limit = 5}) {
    return _localDataSource.queryRecent(limit: limit);
  }

  @override
  Future<DocumentsStats> getStats() => _localDataSource.queryStats();

  @override
  Future<DocumentRecord?> getById(String id) => _localDataSource.queryById(id);

  @override
  Future<void> deleteDocument(DocumentRecord record) async {
    await _fileService.deleteOwnedFile(record.pdfPath);
    // Remove the per-document copy of a custom ID-card image, if any.
    // Settings/form copies (different prefixes) are left untouched.
    final certificate = record.decodeAuthorizationCertificate();
    final imagePath = certificate?.authorizedPerson.idImagePath.trim() ?? '';
    if (imagePath.isNotEmpty && p.basename(imagePath).startsWith('doc_id_')) {
      await _fileService.deleteOwnedAppFile(imagePath);
    }
    await _localDataSource.deleteById(record.id);
  }
}
