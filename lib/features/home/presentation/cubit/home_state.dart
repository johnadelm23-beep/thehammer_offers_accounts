import 'package:equatable/equatable.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.stats = const DocumentsStats(totalCount: 0, thisMonthCount: 0),
    this.recentDocuments = const [],
    this.errorMessage,
  });

  final HomeStatus status;
  final DocumentsStats stats;
  final List<DocumentRecord> recentDocuments;
  final String? errorMessage;

  HomeState copyWith({
    HomeStatus? status,
    DocumentsStats? stats,
    List<DocumentRecord>? recentDocuments,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      stats: stats ?? this.stats,
      recentDocuments: recentDocuments ?? this.recentDocuments,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, stats, recentDocuments, errorMessage];
}

