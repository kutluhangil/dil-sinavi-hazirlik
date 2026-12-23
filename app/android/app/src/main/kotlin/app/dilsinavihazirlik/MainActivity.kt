package app.dilsinavihazirlik

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.dilsinavihazirlik/widget")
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
    }
}
