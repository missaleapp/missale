package app.missale

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Turns pages with the hardware buttons. E-readers map their page buttons
 * to volume or page keys, and Android does not reliably pass volume keys to
 * Flutter, so they are caught here, before the system changes the volume.
 * Only while the reader is open in page mode (the app enables it over the
 * "missale/page_keys" channel); otherwise the buttons work normally.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var turnPages = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The screen's real density: Flutter knows only the logical one, which some
        // e-readers set low (to fit more on the screen), so the app sizes its
        // menus and chant scores by the real one.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "missale/screen").setMethodCallHandler { call, result ->
            if (call.method == "metrics") {
                val m = resources.displayMetrics
                result.success(mapOf("xdpi" to m.xdpi.toDouble(), "density" to m.density.toDouble()))
            } else {
                result.notImplemented()
            }
        }
        // Reporting a problem (lib/features/feedback/feedback.dart): the device,
        // for the report, and the form opened in the browser. An e-reader may
        // have no browser: "open" answers false and the app says where to write.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "missale/device").setMethodCallHandler { call, result ->
            when (call.method) {
                "info" -> {
                    val info = packageManager.getPackageInfo(packageName, 0)
                    @Suppress("DEPRECATION")
                    val build = if (Build.VERSION.SDK_INT >= 28) info.longVersionCode else info.versionCode.toLong()
                    result.success(
                        mapOf(
                            "manufacturer" to Build.MANUFACTURER,
                            "model" to Build.MODEL,
                            "android" to Build.VERSION.RELEASE,
                            "sdk" to Build.VERSION.SDK_INT,
                            "version" to (info.versionName ?: ""),
                            "build" to build,
                        ),
                    )
                }
                "open" -> {
                    val opened = try {
                        startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(call.arguments as String)))
                        true
                    } catch (e: ActivityNotFoundException) {
                        false
                    }
                    result.success(opened)
                }
                else -> result.notImplemented()
            }
        }
        // The home-screen widget's data (DayWidget.kt, lib/data/day_widget.dart).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "missale/widget").setMethodCallHandler { call, result ->
            when (call.method) {
                "until" -> result.success(DayWidget.until(this, call.arguments as String))
                "setLook" -> {
                    DayWidget.setLook(this, call.arguments as String)
                    result.success(null)
                }
                "setDays" -> {
                    DayWidget.setDays(
                        this,
                        call.argument<String>("days")!!,
                        call.argument<String>("until")!!,
                        call.argument<String>("key")!!,
                    )
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "missale/page_keys").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "setEnabled") {
                    turnPages = call.arguments as Boolean
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (turnPages) {
            val direction = when (event.keyCode) {
                KeyEvent.KEYCODE_VOLUME_DOWN, KeyEvent.KEYCODE_PAGE_DOWN -> 1
                KeyEvent.KEYCODE_VOLUME_UP, KeyEvent.KEYCODE_PAGE_UP -> -1
                else -> 0
            }
            if (direction != 0) {
                if (event.action == KeyEvent.ACTION_DOWN) channel?.invokeMethod("turn", direction)
                return true // consumed: no volume change
            }
        }
        return super.dispatchKeyEvent(event)
    }
}
