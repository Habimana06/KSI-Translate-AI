import 'package:flutter/widgets.dart';
import 'package:ksi_translate/services/local_storage_service.dart';

late final LocalStorageService appStorage;

Future<void> bootstrap({String? hiveTestPath}) async {
  WidgetsFlutterBinding.ensureInitialized();
  appStorage = LocalStorageService();
  await appStorage.init(hivePath: hiveTestPath);
}
