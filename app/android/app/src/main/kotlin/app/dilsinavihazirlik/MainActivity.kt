package app.dilsinavihazirlik

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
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
                        .putString("days", call.argument<String>("days"))
                        .putString("exam", call.argument<String>("exam"))
                        .putInt("lasting", call.argument<Int>("lasting") ?: 0)
                        .putString("iconId", call.argument<String>("iconId"))
                        .putBoolean("english", call.argument<Boolean>("english") ?: false)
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

        EventChannel(messenger, "app.dilsinavihazirlik/motion").setStreamHandler(MotionStream(this))
    }
}
