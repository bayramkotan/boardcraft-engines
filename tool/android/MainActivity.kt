package tech.kotan.boardcraft_engines

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** The engine server, bc-db's place and the Download folder for the Flutter side. */
class MainActivity : FlutterActivity() {
    /** Who waits for the answer about the Download folder. */
    private var asked: MethodChannel.Result? = null

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == STORAGE) {
            asked?.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
            asked = null
        }
    }

    companion object {
        private const val STORAGE = 47
    }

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
                        EngineHostService.stopOldApp(this)
                        try {
                            startService(Intent(intent).setAction(EngineHostService.ACTION_STOP))
                        } catch (e: Exception) {
                            stopService(intent)
                        }
                        result.success(null)
                    }
                    // Is the app of before v0.1.30 (another id) still here?
                    "oldApp" -> result.success(
                        try {
                            packageManager.getPackageInfo(EngineHostService.OLD_APP, 0)
                            true
                        } catch (e: Exception) {
                            false
                        }
                    )
                    // Android asks the player before it removes it.
                    "removeOldApp" -> result.success(
                        try {
                            startActivity(
                                Intent(Intent.ACTION_DELETE,
                                    Uri.parse("package:" + EngineHostService.OLD_APP))
                            )
                            true
                        } catch (e: Exception) {
                            false
                        }
                    )
                    // A web page in the browser (lib/open_link.dart).
                    "browse" -> result.success(
                        try {
                            startActivity(
                                Intent(Intent.ACTION_VIEW, Uri.parse(call.argument<String>("url")!!))
                            )
                            true
                        } catch (e: Exception) {
                            false
                        }
                    )
                    // Where bc-db (libbcdb.so) was unpacked.
                    "libraryDir" -> result.success(applicationInfo.nativeLibraryDir)
                    // May the app write to the Download folder? Asks if needed.
                    "storage" -> {
                        val p = Manifest.permission.WRITE_EXTERNAL_STORAGE
                        if (checkSelfPermission(p) == PackageManager.PERMISSION_GRANTED) {
                            result.success(true)
                        } else {
                            asked?.success(false)
                            asked = result
                            requestPermissions(arrayOf(p), STORAGE)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
