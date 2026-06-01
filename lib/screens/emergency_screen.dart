import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ksi_translate/models/app_settings.dart';
import 'package:ksi_translate/providers/app_providers.dart';
import 'package:ksi_translate/widgets/sign_avatar_panel.dart';

class EmergencyItem {
  const EmergencyItem({
    required this.titleRw,
    required this.titleEn,
    required this.tokens,
  });

  final String titleRw;
  final String titleEn;
  final List<String> tokens;
}

final _emergencies = [
  EmergencyItem(
    titleRw: 'Ndarembye',
    titleEn: 'I am sick',
    tokens: ['Ndarembye'],
  ),
  EmergencyItem(
    titleRw: 'Hamagara ambulance',
    titleEn: 'Call ambulance',
    tokens: ['Hamagara', 'Ambulance'],
  ),
  EmergencyItem(
    titleRw: 'Mfasha',
    titleEn: 'Help me',
    tokens: ['Mfasha'],
  ),
  EmergencyItem(
    titleRw: 'Ndi mu kaga',
    titleEn: 'I am in danger',
    tokens: ['Kaga'],
  ),
  EmergencyItem(
    titleRw: 'Hamagara police',
    titleEn: 'Call police',
    tokens: ['Hamagara', 'Police'],
  ),
  EmergencyItem(
    titleRw: 'Ndababara',
    titleEn: 'I am in pain',
    tokens: ['Ndababara'],
  ),
];

class EmergencyScreen extends ConsumerStatefulWidget {
  const EmergencyScreen({super.key});

  static const routePath = '/emergency';

  @override
  ConsumerState<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends ConsumerState<EmergencyScreen> {
  String? _current;
  List<String> _queue = [];
  bool _busy = false;

  Future<void> _play(EmergencyItem item, {bool speak = false}) async {
    setState(() => _busy = true);
    final catalog = ref.read(signCatalogProvider);
    final unity = ref.read(unityBridgeProvider);
    final anims = catalog.tokensToAnimations(item.tokens);
    setState(() {
      _current = anims.isNotEmpty ? anims.first : null;
      _queue = anims.length > 1 ? anims.sublist(1) : [];
    });
    await unity.playSignSequence(anims);
    if (speak) {
      await ref.read(appSettingsProvider.notifier).tts.speak(item.titleRw);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final rw = settings.uiLanguage == AppLanguage.kinyarwanda;

    return Scaffold(
      appBar: AppBar(title: Text(rw ? 'Uburyo bw’ihutirwa' : 'Emergency')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SignAvatarPanel(currentSign: _current, queue: _queue, height: 200),
          const SizedBox(height: 12),
          ..._emergencies.map((e) {
            final title = rw ? e.titleRw : e.titleEn;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: _busy ? null : () => _play(e, speak: false),
                              child: Text(rw ? 'Ikimenyetso' : 'Sign'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _busy ? null : () => _play(e, speak: true),
                              child: Text(rw ? 'Ikimenyetso + ijwi' : 'Sign + voice'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
