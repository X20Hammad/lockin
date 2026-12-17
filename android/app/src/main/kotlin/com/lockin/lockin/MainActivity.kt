package com.lockin.lockin

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onResume() {
        super.onResume()
        FocusBlockingAccessibilityService.onLockinResumed()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            FocusBlockingMethodChannel.CHANNEL_NAME,
        ).setMethodCallHandler(FocusBlockingMethodChannel(this))
    }
}
