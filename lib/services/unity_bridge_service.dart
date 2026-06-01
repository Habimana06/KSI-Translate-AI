import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Sends sign token sequences toward Unity (or logs on Android/iOS channel).
class UnityBridgeService {
  static const _channel = MethodChannel('com.ksitranslate/unity');

  /// JSON shape: `{"signs":["Muraho","Neza"]}` — also sent as structured args.
  Future<bool> playSignSequence(List<String> animationNames) async {
    final clean = animationNames.where((e) => e.trim().isNotEmpty).toList();
    if (clean.isEmpty) return true;
    try {
      final ok = await _channel.invokeMethod<bool>('playSigns', {
        'signs': clean,
        'json': jsonEncode({'signs': clean}),
      });
      return ok ?? true;
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('UnityBridge playSigns: ${e.message}');
      }
      return false;
    } on MissingPluginException {
      if (kDebugMode) {
        debugPrint('UnityBridge: no native handler (expected in pure Flutter debug).');
      }
      return true;
    }
  }
}
