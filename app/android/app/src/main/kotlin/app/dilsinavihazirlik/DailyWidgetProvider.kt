package app.dilsinavihazirlik

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.time.LocalDate
import kotlin.math.max
import kotlin.math.min

class DailyWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (id in appWidgetIds) {
            updateOne(context, appWidgetManager, id)
        }
    }

    companion object {
        const val PREFS = "dilsinavi_widget"

        private fun iconResFor(iconId: String): Int = when (iconId) {
            "v2" -> R.mipmap.ic_launcher_v2
            "v3" -> R.mipmap.ic_launcher_v3
            "v4" -> R.mipmap.ic_launcher_v4
            "v5" -> R.mipmap.ic_launcher_v5
            "v6" -> R.mipmap.ic_launcher_v6
            "v7" -> R.mipmap.ic_launcher_v7
            "v8" -> R.mipmap.ic_launcher_v8
            "v9" -> R.mipmap.ic_launcher_v9
            "v10" -> R.mipmap.ic_launcher_v10
            else -> R.mipmap.ic_launcher
        }

        /** The app writes the coming days in advance; the widget shows the row of today. */
        private fun today(days: String?): JSONObject {
            val rows = JSONArray(days ?: "[]")
            val now = LocalDate.now().toEpochDay()
            val known = (0 until rows.length()).map(rows::getJSONObject)
            return known.lastOrNull { it.getLong("day") <= now } ?: known.firstOrNull() ?: JSONObject()
        }

        fun updateOne(context: Context, mgr: AppWidgetManager, id: Int) {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val today = today(prefs.getString("days", null))
            val done = today.optInt("done")
            val goal = max(1, today.optInt("goal", 30))
            val streak = today.optInt("streak")
            val word = today.optString("word", "ubiquitous")
            val meaning = today.optString("meaning", "her yerde bulunan, yaygın")
            val english = prefs.getBoolean("english", false)
            val exam = prefs.getString("exam", "YDS") ?: "YDS"
            val lasting = prefs.getInt("lasting", 0)
            val iconId = prefs.getString("iconId", "v1") ?: "v1"
            val pct = min(100, (done * 100) / goal)

            val views = RemoteViews(context.packageName, R.layout.widget_daily)
            views.setImageViewResource(R.id.widget_icon, iconResFor(iconId))
            views.setTextViewText(R.id.widget_exam, exam)
            views.setTextViewText(R.id.widget_streak, if (english) "🔥 $streak d" else "🔥 $streak gün")
            views.setTextViewText(R.id.widget_lasting, if (english) "$lasting mastered" else "$lasting kalıcı")
            views.setTextViewText(R.id.widget_progress, if (english) "$done / $goal words" else "$done / $goal kelime")
            views.setTextViewText(R.id.widget_pct, if (english) "$pct%" else "%$pct")
            views.setTextViewText(R.id.widget_title, if (english) "WORD OF THE DAY" else "GÜNÜN KELİMESİ")
            views.setProgressBar(R.id.widget_bar, 100, max(4, pct), false)
            views.setTextViewText(R.id.widget_word, word)
            views.setTextViewText(R.id.widget_meaning, meaning)

            val launch = Intent(context, MainActivity::class.java)
            val pending = PendingIntent.getActivity(
                context, 0, launch, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pending)
            mgr.updateAppWidget(id, views)
        }
    }
}
