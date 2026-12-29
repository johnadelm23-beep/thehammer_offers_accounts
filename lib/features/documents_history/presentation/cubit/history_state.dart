import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';

enum HistoryStatus { initial, loading, loaded, error }

class HistoryState extends Equatable {
  const HistoryState({
    this.status = HistoryStatus.initial,
    this.documents = const [],
    this.searchQuery = '',
    this.dateFilter = DocumentDateFilter.all,
    this.errorMessage,
  });

  final HistoryStatus status;
  final List<DocumentRecord> documents;
  final String searchQuery;
  final DocumentDateFilter dateFilter;
  final String? errorMessage;

  HistoryState copyWith({
    HistoryStatus? status,
    List<DocumentRecord>? documents,
    String? searchQuery,
    DocumentDateFilter? dateFilter,
    String? errorMessage,
  }) {
    return HistoryState(
      status: status ?? this.status,
      documents: documents ?? this.documents,
      searchQuery: searchQuery ?? this.searchQuery,
      dateFilter: dateFilter ?? this.dateFilter,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        documents,
        searchQuery,
        dateFilter,
        errorMessage,
      ];
}

