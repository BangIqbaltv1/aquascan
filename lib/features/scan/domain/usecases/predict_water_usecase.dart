import 'dart:io';
import '../repositories/scan_repository.dart';

class PredictWaterUsecase {
  final ScanRepository _repository;
  PredictWaterUsecase(this._repository);

  Future<void> loadModel() => _repository.loadModel();
  Future<Map<String, double>> call(File image) => _repository.predict(image);
  void dispose() => _repository.dispose();
}