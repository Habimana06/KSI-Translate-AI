import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ksi_translate/models/phrase_entry.dart';
import 'package:ksi_translate/models/sign_entry.dart';
import 'package:ksi_translate/providers/app_providers.dart';
import 'package:uuid/uuid.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  static const routePath = '/admin';

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  final _rw = TextEditingController();
  final _en = TextEditingController();
  final _anim = TextEditingController();
  final _cat = TextEditingController(text: 'general');
  final _phraseRw = TextEditingController();
  final _phraseEn = TextEditingController();
  final _tokens = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _rw.dispose();
    _en.dispose();
    _anim.dispose();
    _cat.dispose();
    _phraseRw.dispose();
    _phraseEn.dispose();
    _tokens.dispose();
    super.dispose();
  }

  Future<void> _saveSign() async {
    if (_rw.text.trim().isEmpty || _anim.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final storage = ref.read(localStorageProvider);
    final id = const Uuid().v4();
    final sign = SignEntry(
      id: id,
      wordKinyarwanda: _rw.text.trim(),
      wordEnglish: _en.text.trim().isEmpty ? _rw.text.trim() : _en.text.trim(),
      animationName: _anim.text.trim(),
      category: _cat.text.trim().isEmpty ? 'general' : _cat.text.trim(),
    );
    await storage.upsertSign(sign);
    if (mounted) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved sign ${sign.animationName}')),
      );
    }
  }

  Future<void> _savePhrase() async {
    if (_phraseRw.text.trim().isEmpty || _tokens.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final storage = ref.read(localStorageProvider);
    final id = const Uuid().v4();
    final tokenList = _tokens.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final phrase = PhraseEntry(
      id: id,
      phraseKinyarwanda: _phraseRw.text.trim(),
      phraseEnglish: _phraseEn.text.trim().isEmpty ? _phraseRw.text.trim() : _phraseEn.text.trim(),
      tokens: tokenList,
      category: _cat.text.trim().isEmpty ? 'general' : _cat.text.trim(),
      offlineAvailable: true,
    );
    await storage.upsertPhrase(phrase);
    if (mounted) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved phrase')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('New sign mapping', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TextField(controller: _rw, decoration: const InputDecoration(labelText: 'Kinyarwanda word')),
              TextField(controller: _en, decoration: const InputDecoration(labelText: 'English gloss')),
              TextField(
                controller: _anim,
                decoration: const InputDecoration(
                  labelText: 'Unity animation name',
                  hintText: 'Muraho',
                ),
              ),
              TextField(controller: _cat, decoration: const InputDecoration(labelText: 'Category')),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _busy ? null : _saveSign,
                icon: const Icon(Icons.save_rounded),
                label: const Text('Save sign'),
              ),
              const SizedBox(height: 28),
              Text('New phrase (tokens)', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TextField(controller: _phraseRw, decoration: const InputDecoration(labelText: 'Phrase (RW)')),
              TextField(controller: _phraseEn, decoration: const InputDecoration(labelText: 'Phrase (EN)')),
              TextField(
                controller: _tokens,
                decoration: const InputDecoration(
                  labelText: 'Tokens (comma-separated)',
                  hintText: 'Ndashaka, Amazi',
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: _busy ? null : _savePhrase,
                icon: const Icon(Icons.save_alt_rounded),
                label: const Text('Save phrase'),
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
