import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_history_usecase.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final GetHistoryUsecase _getHistoryUsecase;
  HistoryCubit(this._getHistoryUsecase) : super(const HistoryState());

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final list = await _getHistoryUsecase();
      emit(state.copyWith(histories: list, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
          isLoading: false, error: 'Gagal memuat riwayat: $e'));
    }
  }
}