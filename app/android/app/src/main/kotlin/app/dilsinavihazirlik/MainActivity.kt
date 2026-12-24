package app.dilsinavihazirlik

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val iconAliases = listOf(
        "v1" to ".LauncherV1",
        "v2" to ".LauncherV2",
        "v3" to ".LauncherV3",
        "v4" to ".LauncherV4",
        "v5" to ".LauncherV5",
        "v6" to ".LauncherV6",
        "v7" to ".LauncherV7",
        "v8" to ".LauncherV8",
        "v9" to ".LauncherV9",
        "v10" to ".LauncherV10",
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "app.dilsinavihazirlik/widget")
            .setMethodCallHandler { call, result ->
                if (call.method == "update") {
                    val prefs = applicationContext.getSharedPreferences(DailyWidgetProvider.PREFS, Context.MODE_PRIVATE)
                    prefs.edit()
                        .putInt("done", (call.argument<Int>("done") ?: 0))
                        .putInt("goal", (call.argument<Int>("goal") ?: 30))
                        .putInt("streak", (call.argument<Int>("streak") ?: 0))
                        .putString("word", call.argument<String>("word") ?: "")
                        .putString("meaning", call.argument<String>("meaning") ?: "")
                        .putString("exam", call.argument<String>("exam") ?: "YDS")
                        .putInt("lasting", (call.argument<Int>("lasting") ?: 0))
                        .putInt("xp", (call.argument<Int>("xp") ?: 0))
                        .putString("iconId", call.argument<String>("iconId") ?: "v1")
                        .apply()
                    val mgr = AppWidgetManager.getInstance(applicationContext)
                    val ids = mgr.getAppWidgetIds(ComponentName(applicationContext, DailyWidgetProvider::class.java))
                    for (id in ids) {
                        DailyWidgetProvider.updateOne(applicationContext, mgr, id)
                    }
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(messenger, "app.dilsinavihazirlik/app_icon")
            .setMethodCallHandler { call, result ->
                val pm = applicationContext.packageManager
                val pkg = applicationContext.packageName
                when (call.method) {
                    "getIcon" -> {
                        val active = iconAliases.firstOrNull { (_, cls) ->
                            val state = pm.getComponentEnabledSetting(ComponentName(pkg, "$pkg$cls"))
                            state == PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                        }?.first ?: "v1"
                        result.success(active)
                    }
                    "setIcon" -> {
                        val id = call.argument<String>("id") ?: "v1"
                        val target = iconAliases.firstOrNull { it.first == id }
                        if (target == null) {
                            result.error("bad_args", "Unknown icon id: $id", null)
                            return@setMethodCallHandler
                        }
                        // Enable new alias first so the launcher icon never momentarily vanishes.
                        pm.setComponentEnabledSetting(
                            ComponentName(pkg, "$pkg${target.second}"),
                            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                            PackageManager.DONT_KILL_APP,
                        )
                        for ((aliasId, cls) in iconAliases) {
                            if (aliasId != id) {
                                pm.setComponentEnabledSetting(
                                    ComponentName(pkg, "$pkg$cls"),
                                    PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                                    PackageManager.DONT_KILL_APP,
                                )
                            }
                        }
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(messenger, "app.dilsinavihazirlik/motion").setStreamHandler(object : EventChannel.StreamHandler {
            private var sensorManager: SensorManager? = null
            private var listener: SensorEventListener? = null
            private var baseX: Float? = null
            private var baseY: Float? = null

            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                val mgr = getSystemService(Context.SENSOR_SERVICE) as? SensorManager ?: return
                val sensor = mgr.getDefaultSensor(Sensor.TYPE_GRAVITY)
                    ?: mgr.getDefaultSensor(Sensor.TYPE_ACCELEROMETER) ?: return
                sensorManager = mgr
                baseX = null
                baseY = null
                val l = object : SensorEventListener {
                    override fun onSensorChanged(event: SensorEvent) {
                        val gx = event.values[0]
                        val gy = event.values[1]
                        if (baseX == null || baseY == null) {
                            baseX = gx
                            baseY = gy
                        }
                        baseX = baseX!! * 0.992f + gx * 0.008f
                        baseY = baseY!! * 0.992f + gy * 0.008f
                        val dx = (-(gx - baseX!!) / 4.2f).coerceIn(-1f, 1f).toDouble()
                        val dy = ((gy - baseY!!) / 4.2f).coerceIn(-1f, 1f).toDouble()
                        events?.success(listOf(dx, dy))
                    }
                    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
                }
                listener = l
                mgr.registerListener(l, sensor, SensorManager.SENSOR_DELAY_GAME)
            }

            override fun onCancel(arguments: Any?) {
                listener?.let { sensorManager?.unregisterListener(it) }
                listener = null
                baseX = null
                baseY = null
            }
        })
    }
}
