import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/home/presentation/cubit/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._historyRepository) : super(const HomeState());

  final DocumentHistoryRepository _historyRepository;

  Future<void> loadDashboard() async {
    emit(state.copyWith(status: HomeStatus.loading, errorMessage: null));
    try {
      final stats = await _historyRepository.getStats();
      final recent = await _historyRepository.getRecentDocuments(limit: 5);
      emit(
        state.copyWith(
          status: HomeStatus.loaded,
          stats: stats,
          recentDocuments: recent,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: HomeStatus.error,
          errorMessage: AppStrings.errorGeneric,
        ),
      );
    }
  }
}

