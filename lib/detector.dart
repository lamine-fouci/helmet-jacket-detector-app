import 'dart:typed_data';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class Detection {
  final Rect box;
  final String label;
  final double score;
  Detection(this.box, this.label, this.score);
}

class Detector {
  late Interpreter interpreter;
  static const int inputSize = 640;
  final List<String> labels = ['helmet', 'jacket'];

  Future<void> load() async {
    interpreter = await Interpreter.fromAsset(
      'model/best_float32.tflite',
      options: InterpreterOptions()..threads = 4,
    );
  }

  Future<List<Detection>> detect(CameraImage image) async {
    img.Image resized = _preprocess(image);
    Float32List input = _imageToFloat32(resized);

    var output = List.generate(
      1,
      (_) => List.generate(8400, (_) => List.filled(6, 0.0)),
    );

    interpreter.run(input.buffer, output);

    return _parse(output[0]);
  }

  List<Detection> _parse(List<List<double>> output) {
    List<Detection> detections = [];
    for (var row in output) {
      double x = row[0];
      double y = row[1];
      double w = row[2];
      double h = row[3];
      for (int c = 0; c < labels.length; c++) {
        double score = row[4 + c];
        if (score > 0.5) {
          detections.add(
            Detection(
              Rect.fromLTWH(
                (x - w / 2) * inputSize,
                (y - h / 2) * inputSize,
                w * inputSize,
                h * inputSize,
              ),
              labels[c],
              score,
            ),
          );
        }
      }
    }
    return detections;
  }

  img.Image _preprocess(CameraImage image) {
    final img.Image imgImage = img.Image.fromBytes(
      width: image.width,
      height: image.height,
      bytes: image.planes[0].bytes.buffer,
    );
    return img.copyResize(imgImage, width: inputSize, height: inputSize);
  }

  Float32List _imageToFloat32(img.Image image) {
    final buffer = Float32List(640 * 640 * 3);
    int index = 0;
    for (int y = 0; y < 640; y++) {
      for (int x = 0; x < 640; x++) {
        final p = image.getPixel(x, y);
        buffer[index++] = ((p.r.toInt() >> 16) & 0xFF) / 255.0;
        buffer[index++] = ((p.g.toInt() >> 8) & 0xFF) / 255.0;
        buffer[index++] = (p.b.toInt() & 0xFF) / 255.0;
      }
    }
    return buffer;
  }
}
