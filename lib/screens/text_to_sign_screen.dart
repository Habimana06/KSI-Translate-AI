import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ksi_translate/providers/app_providers.dart';
import 'package:ksi_translate/widgets/sign_avatar_panel.dart';

class TextToSignScreen extends ConsumerStatefulWidget {
  const TextToSignScreen({super.key});

  static const routePath = '/text-sign';

  @override
  ConsumerState<TextToSignScreen> createState() => _TextToSignScreenState();
}

class _TextToSignScreenState extends ConsumerState<TextToSignScreen> {
  final _ctrl = TextEditingController();
  bool _busy = false;
  String? _currentSign;
  List<String> _queue = [];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _translate() async {
    final raw = _ctrl.text;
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
      appBar: AppBar(title: const Text('Text → Sign')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SignAvatarPanel(currentSign: _currentSign, queue: _queue),
              const SizedBox(height: 16),
              TextField(
                controller: _ctrl,
                minLines: 3,
                maxLines: 8,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  hintText: 'e.g. Ndashaka kujya kwa muganga ejo.',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _translate,
                  icon: const Icon(Icons.sign_language_rounded),
                  label: const Text('Translate to signs'),
                ),
              ),
            ],
          ),
          if (_busy)
            const ModalBarrier(dismissible: false, color: Color(0x33000000)),
          if (_busy) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
