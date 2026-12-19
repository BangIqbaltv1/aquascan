import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class TFLiteService {
  late Interpreter _interpreter;
  late List<String> _labels;

  Future<void> loadModel() async {
    final options = InterpreterOptions()..threads = 4;
    _interpreter = await Interpreter.fromAsset(
        'assets/aquascan_mobilenetv2.tflite',
        options: options);

    final labelData = await rootBundle.loadString('assets/class_names.txt');
    _labels = labelData.split('\n').where((s) => s.isNotEmpty).toList();
  }

  Future<Map<String, double>> predict(File imageFile) async {
    final imageBytes = await imageFile.readAsBytes();
    img.Image? image = img.decodeImage(imageBytes);
    image = img.copyResize(image!, width: 224, height: 224);

    var input = List.generate(
        1,
        (i) => List.generate(
            224,
            (y) => List.generate(224, (x) {
                  final pixel = image!.getPixel(x, y);
                  return [
                    (pixel.r / 127.5) - 1.0,
                    (pixel.g / 127.5) - 1.0,
                    (pixel.b / 127.5) - 1.0,
                  ];
                })));

    var output = List.filled(1, List.filled(_labels.length, 0.0));

    _interpreter.run(input, output);

    Map<String, double> results = {};
    for (int i = 0; i < _labels.length; i++) {
      results[_labels[i]] = output[0][i];
    }
    return results;
  }

  void dispose() {
    _interpreter.close();
  }
}