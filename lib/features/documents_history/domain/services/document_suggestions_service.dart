import 'package:thehammer_docs/features/documents_history/domain/entities/document_suggestions.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';

/// Loads autocomplete suggestions from saved document history.
///
/// Never throws: any failure degrades silently to no suggestions so form
/// opening is never blocked by suggestion loading.
class DocumentSuggestionsService {
  const DocumentSuggestionsService(this._historyRepository);

  final DocumentHistoryRepository _historyRepository;

  Future<DocumentSuggestions> load() async {
    try {
      final records = await _historyRepository.getDocuments();
      return DocumentSuggestions.fromRecords(records);
    } catch (_) {
      return DocumentSuggestions.empty;
    }
  }
}
