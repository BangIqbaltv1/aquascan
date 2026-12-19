import 'dart:io';
import '../../../../core/services/tflite_service.dart';

class TfliteLocalDataSource {
  final TFLiteService _service = TFLiteService();

  Future<void> loadModel() => _service.loadModel();
  Future<Map<String, double>> predict(File image) => _service.predict(image);
  void dispose() => _service.dispose();
}