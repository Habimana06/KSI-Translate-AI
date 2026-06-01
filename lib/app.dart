import 'package:flutter/material.dart';
import 'package:ksi_translate/core/app_router.dart';
import 'package:ksi_translate/core/app_theme.dart';

final _appRouter = createAppRouter();

class KsiApp extends StatelessWidget {
  const KsiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'KSI Translate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: _appRouter,
    );
  }
}
