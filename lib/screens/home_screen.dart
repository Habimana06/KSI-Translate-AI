import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ksi_translate/models/app_settings.dart';
import 'package:ksi_translate/providers/app_providers.dart';
import 'package:ksi_translate/screens/dictionary_screen.dart';
import 'package:ksi_translate/screens/emergency_screen.dart';
import 'package:ksi_translate/screens/settings_screen.dart';
import 'package:ksi_translate/screens/sign_to_text_screen.dart';
import 'package:ksi_translate/screens/text_to_sign_screen.dart';
import 'package:ksi_translate/screens/voice_to_sign_screen.dart';
import 'package:ksi_translate/widgets/ksi_primary_button.dart';
import 'package:ksi_translate/screens/admin_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const routePath = '/home';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final isRw = settings.uiLanguage == AppLanguage.kinyarwanda;

    String t(String rw, String en) => isRw ? rw : en;

    return Scaffold(
      appBar: AppBar(
        title: Text(t('Ahabanza', 'Home')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(SettingsScreen.routePath),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text(
            t('KSI Translate', 'KSI Translate'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            t(
              'Guhuza abakererabushake n’abumva: ijwi, inyandiko, n’ikimenyetso.',
              'Connect Deaf and hearing people with voice, text, and signs.',
            ),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
          ),
          const SizedBox(height: 20),
          KsiPrimaryButton(
            label: t('Ijwi → Ikimenyetso', 'Voice → Sign'),
            icon: Icons.mic_rounded,
            onTap: () => context.push(VoiceToSignScreen.routePath),
          ),
          const SizedBox(height: 10),
          KsiPrimaryButton(
            label: t('Inyandiko → Ikimenyetso', 'Text → Sign'),
            icon: Icons.keyboard_rounded,
            onTap: () => context.push(TextToSignScreen.routePath),
          ),
          const SizedBox(height: 10),
          KsiPrimaryButton(
            label: t('Ikimenyetso → Inyandiko', 'Sign → Text'),
            icon: Icons.camera_front_rounded,
            onTap: () => context.push(SignToTextScreen.routePath),
          ),
          const SizedBox(height: 10),
          KsiPrimaryButton(
            label: t('Inkoranya', 'Dictionary'),
            icon: Icons.menu_book_rounded,
            onTap: () => context.push(DictionaryScreen.routePath),
          ),
          const SizedBox(height: 10),
          KsiPrimaryButton(
            label: t('Uburyo bw’ihutirwa', 'Emergency mode'),
            icon: Icons.emergency_rounded,
            onTap: () => context.push(EmergencyScreen.routePath),
          ),
          if (settings.isAdmin) ...[
            const SizedBox(height: 10),
            KsiPrimaryButton(
              label: t('Ubuyobozi (admin)', 'Admin'),
              icon: Icons.admin_panel_settings_outlined,
              onTap: () => context.push(AdminScreen.routePath),
            ),
          ],
        ],
      ),
    );
  }
}
