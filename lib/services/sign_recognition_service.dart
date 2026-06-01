import 'dart:math';

import 'package:camera/camera.dart';
import 'package:ksi_translate/models/sign_entry.dart';

/// Prototype sign recognition: MediaPipe + TFLite pipeline is documented in /docs.
/// This class performs camera lifecycle and **demo classification** from a small label set.
class SignRecognitionService {
  SignRecognitionService({List<SignEntry>? labels}) : _labels = labels ?? const [];

  List<SignEntry> _labels;
  final _random = Random();

  void updateLabels(List<SignEntry> labels) => _labels = labels;

  Future<CameraController?> openPreviewCamera() async {
    final cams = await availableCameras();
    if (cams.isEmpty) return null;
    final cam = cams.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cams.first,
    );
    final controller = CameraController(
      cam,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );
    await controller.initialize();
    return controller;
  }

  /// Replace with TFLite `runForFrame` + MediaPipe landmarks in production.
  Future<SignRecognitionResult> classifyFrameDemo() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (_labels.isEmpty) {
      return const SignRecognitionResult(label: 'Unknown', confidence: 0);
    }
    final pick = _labels[_random.nextInt(_labels.length)];
    return SignRecognitionResult(
      label: pick.animationName,
      confidence: 0.55 + _random.nextDouble() * 0.35,
      wordKinyarwanda: pick.wordKinyarwanda,
      wordEnglish: pick.wordEnglish,
    );
  }
}

class SignRecognitionResult {
  const SignRecognitionResult({
    required this.label,
    required this.confidence,
    this.wordKinyarwanda,
    this.wordEnglish,
  });

  final String label;
  final double confidence;
  final String? wordKinyarwanda;
  final String? wordEnglish;
}
