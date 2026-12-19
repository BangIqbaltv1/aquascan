import 'dart:io';

abstract class ScanRepository {
  Future<void> loadModel();
  Future<Map<String, double>> predict(File image);
  void dispose();
}