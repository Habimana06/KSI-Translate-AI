import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ksi_translate/models/sign_entry.dart';
import 'package:ksi_translate/providers/app_providers.dart';
import 'package:ksi_translate/widgets/sign_avatar_panel.dart';

class DictionaryScreen extends ConsumerStatefulWidget {
  const DictionaryScreen({super.key});

  static const routePath = '/dictionary';

  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  String _query = '';
  String? _category;
  String? _currentSign;
  List<String> _queue = [];
  bool _playing = false;

  List<SignEntry> _filtered(List<SignEntry> all) {
    return all.where((s) {
      if (_category != null && s.category != _category) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return s.wordKinyarwanda.toLowerCase().contains(q) ||
          s.wordEnglish.toLowerCase().contains(q) ||
          s.animationName.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _play(SignEntry s) async {
    setState(() {
      _playing = true;
      _currentSign = s.animationName;
      _queue = [];
    });
    await ref.read(unityBridgeProvider).playSignSequence([s.animationName]);
    if (mounted) setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(signCatalogProvider);
    final all = catalog.allSigns();
    final signs = _filtered(all);
    final categories = all.map((e) => e.category).toSet().toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('Dictionary')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: SignAvatarPanel(
              currentSign: _currentSign,
              queue: _queue,
              height: 180,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                const SizedBox(width: 8),
                ...categories.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (v) => setState(() => _category = v ? c : null),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: signs.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final s = signs[i];
                return ListTile(
                  tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  title: Text(s.wordKinyarwanda),
                  subtitle: Text('${s.wordEnglish} · ${s.animationName}'),
                  trailing: _playing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.play_circle_outline_rounded),
                  onTap: _playing ? null : () => _play(s),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
