import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ksi_translate/providers/app_providers.dart';

class SignToTextScreen extends ConsumerStatefulWidget {
  const SignToTextScreen({super.key});

  static const routePath = '/sign-text';

  @override
  ConsumerState<SignToTextScreen> createState() => _SignToTextScreenState();
}

class _SignToTextScreenState extends ConsumerState<SignToTextScreen> {
  CameraController? _cam;
  bool _busy = false;
  String _output = '';

  @override
  void dispose() {
    _cam?.dispose();
    super.dispose();
  }

  Future<void> _ensureCamera() async {
    final cam = _cam;
    if (cam != null && cam.value.isInitialized) return;
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera permission is required.')),
        );
      }
      return;
    }
    setState(() => _busy = true);
    final svc = ref.read(signRecognitionProvider);
    final c = await svc.openPreviewCamera();
    if (mounted) {
      setState(() {
        _cam = c;
        _busy = false;
      });
    }
  }

  Future<void> _runRecognition() async {
    await _ensureCamera();
    if (_cam == null || !_cam!.value.isInitialized) return;
    setState(() => _busy = true);
    final svc = ref.read(signRecognitionProvider);
    final res = await svc.classifyFrameDemo();
    final labelRw = res.wordKinyarwanda ?? res.label;
    final labelEn = res.wordEnglish ?? '';
    setState(() {
      _output =
          '${res.label} (${(res.confidence * 100).toStringAsFixed(0)}%)\n$labelRw / $labelEn';
      _busy = false;
    });
  }

  Future<void> _speak() async {
    final notifier = ref.read(appSettingsProvider.notifier);
    final parts = _output.split('\n');
    final text = parts.isNotEmpty ? parts.first : _output;
    if (text.trim().isEmpty) return;
    await notifier.tts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    final preview = _cam;
    return Scaffold(
      appBar: AppBar(title: const Text('Sign → Text')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 3 / 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: preview != null && preview.value.isInitialized
                  ? CameraPreview(preview)
                  : Container(
                      color: Colors.black12,
                      alignment: Alignment.center,
                      child: Text(
                        'Camera preview',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy ? null : _ensureCamera,
                  icon: const Icon(Icons.videocam_rounded),
                  label: const Text('Open camera'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: _busy ? null : _runRecognition,
                  icon: const Icon(Icons.psychology_rounded),
                  label: const Text('Recognize'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Prototype classifier (demo). Replace with MediaPipe + TFLite — see docs.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
          ),
          const SizedBox(height: 12),
          Text('Output', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          SelectableText(_output.isEmpty ? '—' : _output),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _output.isEmpty ? null : _speak,
              icon: const Icon(Icons.volume_up_rounded),
              label: const Text('Speak (TTS)'),
            ),
          ),
          if (_busy) const LinearProgressIndicator(),
        ],
      ),
    );
  }
}
