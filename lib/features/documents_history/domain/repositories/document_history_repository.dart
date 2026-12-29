import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';

enum DocumentDateFilter { all, thisMonth, last30Days }

abstract class DocumentHistoryRepository {
  Future<void> saveDocument(DocumentRecord record);
  Future<List<DocumentRecord>> getDocuments({
    String query = '',
    DocumentDateFilter dateFilter = DocumentDateFilter.all,
  });
  Future<List<DocumentRecord>> getRecentDocuments({int limit = 5});
  Future<DocumentsStats> getStats();
  Future<DocumentRecord?> getById(String id);
  Future<void> deleteDocument(DocumentRecord record);
}

