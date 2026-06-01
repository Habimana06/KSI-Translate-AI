import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ksi_translate/screens/dictionary_screen.dart';
import 'package:ksi_translate/screens/emergency_screen.dart';
import 'package:ksi_translate/screens/home_screen.dart';
import 'package:ksi_translate/screens/settings_screen.dart';
import 'package:ksi_translate/screens/sign_to_text_screen.dart';
import 'package:ksi_translate/screens/splash_screen.dart';
import 'package:ksi_translate/screens/text_to_sign_screen.dart';
import 'package:ksi_translate/screens/voice_to_sign_screen.dart';
import 'package:ksi_translate/screens/admin_screen.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: SplashScreen.routePath,
    routes: [
      GoRoute(
        path: SplashScreen.routePath,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: HomeScreen.routePath,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: VoiceToSignScreen.routePath,
        builder: (context, state) => const VoiceToSignScreen(),
      ),
      GoRoute(
        path: TextToSignScreen.routePath,
        builder: (context, state) => const TextToSignScreen(),
      ),
      GoRoute(
        path: SignToTextScreen.routePath,
        builder: (context, state) => const SignToTextScreen(),
      ),
      GoRoute(
        path: DictionaryScreen.routePath,
        builder: (context, state) => const DictionaryScreen(),
      ),
      GoRoute(
        path: EmergencyScreen.routePath,
        builder: (context, state) => const EmergencyScreen(),
      ),
      GoRoute(
        path: SettingsScreen.routePath,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AdminScreen.routePath,
        builder: (context, state) => const AdminScreen(),
      ),
    ],
  );
}
