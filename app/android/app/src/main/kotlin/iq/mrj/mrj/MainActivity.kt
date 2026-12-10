package iq.mrj.mrj

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.BatteryManager
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

// FragmentActivity: local_auth shows the system fingerprint / screen-lock prompt (plan 10.1 app lock).
class MainActivity : FlutterFragmentActivity() {
    // Answered when the rep closes the notification permission prompt.
    private var notificationResult: MethodChannel.Result? = null

    // The engine outlives the screen: if the rep swipes the app away during a shift, the Dart side
    // keeps running under the location foreground service and the track continues (plan section 9).
    override fun provideFlutterEngine(context: Context): FlutterEngine {
        val cache = FlutterEngineCache.getInstance()
        return cache.get(ENGINE) ?: FlutterEngine(context.applicationContext).also {
            it.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
            cache.put(ENGINE, it)
        }
    }

    override fun shouldDestroyEngineWithHost(): Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val app = applicationContext
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mrj/device").setMethodCallHandler { call, result ->
            when (call.method) {
                // Battery level stored with each track point.
                "battery" -> {
                    val pct = (app.getSystemService(Context.BATTERY_SERVICE) as BatteryManager)
                        .getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
                    result.success(if (pct in 0..100) pct else null)
                }
                // "Allow all the time", asked on its own after "While using the app": Android 11+ ignores
                // a request that also names the foreground permissions, and opens the setting for this one.
                "requestAlways" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        requestPermissions(arrayOf(Manifest.permission.ACCESS_BACKGROUND_LOCATION), BACKGROUND_REQUEST)
                    }
                    result.success(null)
                }
                // Android 13+ shows the "shift is on" notification only with this permission. Answers once
                // the prompt closes, so the location prompts that follow don't collide with it.
                "requestNotifications" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                        checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
                    ) {
                        notificationResult?.success(null)
                        notificationResult = result
                        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), NOTIFICATION_REQUEST)
                    } else {
                        result.success(null)
                    }
                }
                // Battery optimisation (Doze, and the stricter savers of Xiaomi, Oppo, Samsung) stops the
                // tracking service; the exemption keeps it running for the whole shift.
                "batteryExempt" -> {
                    val pm = app.getSystemService(Context.POWER_SERVICE) as PowerManager
                    result.success(pm.isIgnoringBatteryOptimizations(app.packageName))
                }
                "requestBatteryExempt" -> {
                    try {
                        startActivity(
                            Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, Uri.parse("package:${app.packageName}"))
                        )
                    } catch (e: Exception) {
                        // Some phones hide the direct prompt: open the battery optimisation list instead.
                        try {
                            startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                        } catch (_: Exception) {
                        }
                    }
                    result.success(null)
                }
                "significantChanges" -> result.success(null) // iOS only
                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == NOTIFICATION_REQUEST) {
            notificationResult?.success(null)
            notificationResult = null
        }
    }

    private companion object {
        const val ENGINE = "main"
        const val BACKGROUND_REQUEST = 7301
        const val NOTIFICATION_REQUEST = 7302
    }
}
