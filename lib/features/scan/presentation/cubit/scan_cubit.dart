import 'dart:convert';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../history/domain/entities/history.dart';
import '../../../history/domain/usecases/save_history_usecase.dart';
import '../../domain/usecases/predict_water_usecase.dart';
import 'scan_state.dart';

class ScanCubit extends Cubit<ScanState> {
  final PredictWaterUsecase _predictUsecase;
  final SaveHistoryUsecase _saveHistoryUsecase;
  final ImagePicker _picker = ImagePicker();

  ScanCubit(this._predictUsecase, this._saveHistoryUsecase)
      : super(const ScanState());

  Future<void> initModel() async {
    try {
      await _predictUsecase.loadModel();
      emit(state.copyWith(isModelLoaded: true));
    } catch (e) {
      emit(state.copyWith(error: 'Gagal memuat model: $e'));
    }
  }

  Future<void> pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source);
    if (picked == null) return;
    emit(state.copyWith(
      imagePath: picked.path,
      clearResults: true,
      clearMessage: true,
    ));
  }

  Future<void> analyze() async {
    final path = state.imagePath;
    if (path == null) return;
    emit(state.copyWith(isAnalyzing: true, clearMessage: true));
    try {
      final results = await _predictUsecase(File(path));
      emit(state.copyWith(results: results, isAnalyzing: false));
    } catch (e) {
      emit(state.copyWith(isAnalyzing: false, error: 'Error: $e'));
    }
  }

  Future<void> saveToHistory() async {
    final results = state.results;
    final path = state.imagePath;
    if (results == null || path == null) return;

    emit(state.copyWith(isSaving: true, clearMessage: true));
    try {
      final topEntry =
          results.entries.reduce((a, b) => a.value > b.value ? a : b);
      final history = History(
        label: topEntry.key,
        confidence: topEntry.value,
        timestamp: DateTime.now().toString().substring(0, 19),
        imagePath: path,
        probabilities: jsonEncode(results),
      );
      await _saveHistoryUsecase(history);
      emit(state.copyWith(
          isSaving: false, infoMessage: 'Hasil berhasil disimpan!'));
    } catch (e) {
      emit(state.copyWith(isSaving: false, error: 'Gagal menyimpan: $e'));
    }
  }

  void clearMessage() => emit(state.copyWith(clearMessage: true));

  @override
  Future<void> close() {
    _predictUsecase.dispose();
    return super.close();
  }
}