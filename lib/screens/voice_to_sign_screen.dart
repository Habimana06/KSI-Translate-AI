import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ksi_translate/providers/app_providers.dart';
import 'package:ksi_translate/widgets/sign_avatar_panel.dart';

class VoiceToSignScreen extends ConsumerStatefulWidget {
  const VoiceToSignScreen({super.key});

  static const routePath = '/voice-sign';

  @override
  ConsumerState<VoiceToSignScreen> createState() => _VoiceToSignScreenState();
}

class _VoiceToSignScreenState extends ConsumerState<VoiceToSignScreen> {
  final _textCtrl = TextEditingController();
  bool _busy = false;
  bool _listening = false;
  String? _currentSign;
  List<String> _queue = [];

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleListen() async {
    final stt = ref.read(deviceSttProvider);
    final settings = ref.read(appSettingsProvider);
    if (_listening) {
      await stt.stop();
      setState(() => _listening = false);
      return;
    }
    final mic = await Permission.microphone.request();
    if (!mic.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone permission is required.')),
        );
      }
      return;
    }
    setState(() => _busy = true);
    final ok = await stt.init();
    if (!ok) {
      setState(() => _busy = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Speech recognition unavailable on this device.')),
        );
      }
      return;
    }
    setState(() {
      _busy = false;
      _listening = true;
    });
    await stt.listen(
      localeId: settings.sttLanguageCode,
      onResult: (t) {
        if (mounted) _textCtrl.text = t;
      },
    );
    if (mounted) setState(() => _listening = false);
  }

  Future<void> _translate() async {
    final raw = _textCtrl.text;
    if (raw.trim().isEmpty) return;
    setState(() => _busy = true);
    final nlp = ref.read(nlpProvider);
    final catalog = ref.read(signCatalogProvider);
    final unity = ref.read(unityBridgeProvider);
    final tokens = nlp.normalizeToSignTokens(raw);
    final anims = catalog.tokensToAnimations(tokens);
    setState(() {
      _currentSign = anims.isNotEmpty ? anims.first : null;
      _queue = anims.length > 1 ? anims.sublist(1) : [];
    });
    await unity.playSignSequence(anims);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voice → Sign')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SignAvatarPanel(currentSign: _currentSign, queue: _queue),
              const SizedBox(height: 16),
              TextField(
                controller: _textCtrl,
                minLines: 2,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Recognized text',
                  hintText: 'Tap the mic and speak (Kinyarwanda or English)',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _toggleListen,
                      icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded),
                      label: Text(_listening ? 'Stop' : 'Listen'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: _busy ? null : _translate,
                      icon: const Icon(Icons.sign_language_rounded),
                      label: const Text('Translate'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Tip: add an OpenAI key in Settings to use Whisper for higher-quality Kinyarwanda transcription (record flow can be wired separately).',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
              ),
            ],
          ),
          if (_busy)
            const ModalBarrier(
              dismissible: false,
              color: Color(0x33000000),
            ),
          if (_busy)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
