import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ksi_translate/models/app_settings.dart';
import 'package:ksi_translate/providers/app_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const routePath = '/settings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final storage = ref.read(localStorageProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Language', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<AppLanguage>(
            segments: const [
              ButtonSegment(value: AppLanguage.kinyarwanda, label: Text('Kinyarwanda')),
              ButtonSegment(value: AppLanguage.english, label: Text('English')),
            ],
            selected: {settings.uiLanguage},
            onSelectionChanged: (s) {
              final lang = s.first;
              final next = settings.copyWith(
                uiLanguage: lang,
                sttLanguageCode: lang == AppLanguage.kinyarwanda ? 'rw_RW' : 'en_US',
                ttsLanguageCode: lang == AppLanguage.kinyarwanda ? 'rw-RW' : 'en-US',
              );
              notifier.update(next);
            },
          ),
          const SizedBox(height: 20),
          Text('Speech-to-text locale', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: settings.sttLanguageCode,
            decoration: const InputDecoration(
              hintText: 'rw_RW, en_US, …',
            ),
            onFieldSubmitted: (v) => notifier.update(settings.copyWith(sttLanguageCode: v.trim())),
          ),
          const SizedBox(height: 12),
          Text('Text-to-speech locale', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: settings.ttsLanguageCode,
            decoration: const InputDecoration(
              hintText: 'rw-RW, en-US, …',
            ),
            onFieldSubmitted: (v) => notifier.update(settings.copyWith(ttsLanguageCode: v.trim())),
          ),
          const SizedBox(height: 20),
          Text('Whisper API (optional)', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: settings.whisperApiKey,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'OpenAI API key',
              hintText: 'sk-…',
            ),
            onFieldSubmitted: (v) => notifier.update(settings.copyWith(whisperApiKey: v.trim())),
          ),
          const SizedBox(height: 20),
          Text('Accessibility', style: Theme.of(context).textTheme.titleMedium),
          SwitchListTile(
            title: const Text('High contrast'),
            value: settings.highContrast,
            onChanged: (v) => notifier.update(settings.copyWith(highContrast: v)),
          ),
          SwitchListTile(
            title: const Text('Reduce motion'),
            value: settings.reduceMotion,
            onChanged: (v) => notifier.update(settings.copyWith(reduceMotion: v)),
          ),
          SwitchListTile(
            title: const Text('Admin tools'),
            subtitle: const Text('Show dictionary upload entry on home'),
            value: settings.isAdmin,
            onChanged: (v) => notifier.update(settings.copyWith(isAdmin: v)),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () async {
              await storage.clearCache();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Local cache cleared and re-seeded.')),
                );
              }
            },
            icon: const Icon(Icons.delete_sweep_rounded),
            label: const Text('Clear cache & reload offline pack'),
          ),
        ],
      ),
    );
  }
}
