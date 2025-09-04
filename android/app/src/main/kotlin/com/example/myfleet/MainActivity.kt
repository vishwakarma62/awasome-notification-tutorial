package com.example.myfleet

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "notification_dismiss"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "notificationDismissed" -> {
                    // This will be called from native side when notification is dismissed
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    companion object {
        var methodChannel: MethodChannel? = null
        
        fun notifyDismissal() {
            methodChannel?.invokeMethod("onNotificationDismissed", null)
        }
    }
}