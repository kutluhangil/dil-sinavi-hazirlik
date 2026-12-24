package app.dilsinavihazirlik

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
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
