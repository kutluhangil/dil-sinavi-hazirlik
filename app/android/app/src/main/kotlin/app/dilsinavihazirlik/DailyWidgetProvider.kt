package app.dilsinavihazirlik

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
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

        fun updateOne(context: Context, mgr: AppWidgetManager, id: Int) {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val done = prefs.getInt("done", 0)
            val goal = max(1, prefs.getInt("goal", 30))
            val streak = prefs.getInt("streak", 0)
            val word = prefs.getString("word", "ubiquitous") ?: "ubiquitous"
            val meaning = prefs.getString("meaning", "her yerde bulunan, yaygın") ?: ""
            val exam = prefs.getString("exam", "YDS") ?: "YDS"
            val lasting = prefs.getInt("lasting", 0)
            val iconId = prefs.getString("iconId", "v1") ?: "v1"
            val pct = min(100, (done * 100) / goal)

            val views = RemoteViews(context.packageName, R.layout.widget_daily)
            views.setImageViewResource(R.id.widget_icon, iconResFor(iconId))
            views.setTextViewText(R.id.widget_exam, exam)
            views.setTextViewText(R.id.widget_streak, "🔥 $streak gün")
            views.setTextViewText(R.id.widget_lasting, "$lasting kalıcı")
            views.setTextViewText(R.id.widget_progress, "$done / $goal kelime")
            views.setTextViewText(R.id.widget_pct, "%$pct")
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
