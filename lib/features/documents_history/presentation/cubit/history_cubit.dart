import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/documents_history/presentation/cubit/history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._repository) : super(const HistoryState());

  final DocumentHistoryRepository _repository;

  Future<void> loadDocuments({
    String? query,
    DocumentDateFilter? dateFilter,
  }) async {
    final nextQuery = query ?? state.searchQuery;
    final nextFilter = dateFilter ?? state.dateFilter;

    emit(
      state.copyWith(
        status: HistoryStatus.loading,
        searchQuery: nextQuery,
        dateFilter: nextFilter,
        errorMessage: null,
      ),
    );
    try {
      final list = await _repository.getDocuments(
        query: nextQuery,
        dateFilter: nextFilter,
      );
      emit(
        state.copyWith(
          status: HistoryStatus.loaded,
          documents: list,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: HistoryStatus.error,
          errorMessage: AppStrings.errorGeneric,
        ),
      );
    }
  }

  Future<bool> deleteDocument(DocumentRecord record) async {
    try {
      await _repository.deleteDocument(record);
      await loadDocuments();
      return true;
    } catch (_) {
      emit(state.copyWith(errorMessage: AppStrings.errorGeneric));
      return false;
    }
  }
}

