package com.ksitranslate.ksi_translate

import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.ksitranslate/unity"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "playSigns" -> {
                    @Suppress("UNCHECKED_CAST")
                    val signs = call.argument<List<String>>("signs") ?: emptyList()
                    val json = call.argument<String>("json")
                    Log.d("KsiUnityBridge", "playSigns signs=$signs json=$json")
                    // Forward to Unity activity / FlutterUnity when integrated.
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
}
