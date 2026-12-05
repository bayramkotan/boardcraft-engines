package com.bayramkotan.boardcraft_engines

import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Starts and stops the engine server for the Flutter side. */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "boardcraft_engines/host")
            .setMethodCallHandler { call, result ->
                val intent = Intent(this, EngineHostService::class.java)
                when (call.method) {
                    "start" -> {
                        // The port chosen in the app (47811 unless changed).
                        intent.putExtra(EngineHostService.EXTRA_PORT,
                            call.argument<Int>("port") ?: EngineHostService.PORT)
                        if (Build.VERSION.SDK_INT >= 26) startForegroundService(intent)
                        else startService(intent)
                        result.success(null)
                    }
                    "stop" -> {
                        // The service's own stop: closes the port, ends the
                        // engines and removes the notification.
                        try {
                            startService(Intent(intent).setAction(EngineHostService.ACTION_STOP))
                        } catch (e: Exception) {
                            stopService(intent)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
