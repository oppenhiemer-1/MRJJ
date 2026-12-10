package iq.mrj.mrj

import android.Manifest
import android.content.Context
import android.os.BatteryManager
import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

// FragmentActivity: local_auth shows the system fingerprint / screen-lock prompt (plan 10.1 app lock).
class MainActivity : FlutterFragmentActivity() {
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
                "significantChanges" -> result.success(null) // iOS only
                else -> result.notImplemented()
            }
        }
    }

    private companion object {
        const val ENGINE = "main"
        const val BACKGROUND_REQUEST = 7301
    }
}
