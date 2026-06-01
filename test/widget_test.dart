import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ksi_translate/app.dart';
import 'package:ksi_translate/bootstrap.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('ksi_translate_test_');
    await bootstrap(hiveTestPath: tempDir.path);
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      try {
        await tempDir.delete(recursive: true);
      } on FileSystemException {
        // Windows may keep handles briefly; temp dir is disposable.
      }
    }
  });

  testWidgets('App boots', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: KsiApp()));
    await tester.pump();
    expect(find.textContaining('KSI'), findsWidgets);
    await tester.pump(const Duration(seconds: 1));
  });
}
