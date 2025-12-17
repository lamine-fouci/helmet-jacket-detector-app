import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'detector.dart';
import 'overlay.dart';

class CameraView extends StatefulWidget {
  const CameraView({super.key});

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  CameraController? controller;
  final Detector detector = Detector();
  List<Detection> detections = [];
  bool busy = false;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    final cameras = await availableCameras();
    controller = CameraController(cameras[0], ResolutionPreset.medium);
    await controller!.initialize();
    await detector.load();

    controller!.startImageStream((image) async {
      if (!busy) {
        busy = true;
        detections = await detector.detect(image);
        setState(() {});
        busy = false;
      }
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          CameraPreview(controller!),
          CustomPaint(painter: OverlayPainter(detections)),
        ],
      ),
    );
  }
}