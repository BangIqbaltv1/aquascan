import 'dart:io';
import '../../domain/repositories/scan_repository.dart';
import '../datasources/tflite_local_datasource.dart';

class ScanRepositoryImpl implements ScanRepository {
  final TfliteLocalDataSource _dataSource;
  ScanRepositoryImpl(this._dataSource);

  @override
  Future<void> loadModel() => _dataSource.loadModel();

  @override
  Future<Map<String, double>> predict(File image) => _dataSource.predict(image);

  @override
  void dispose() => _dataSource.dispose();
}