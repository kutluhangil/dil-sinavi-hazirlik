package app.dilsinavihazirlik

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class DailyWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (id in appWidgetIds) {
            updateOne(context, appWidgetManager, id)
        }
    }

    companion object {
        const val PREFS = "dilsinavi_widget"

        fun updateOne(context: Context, mgr: AppWidgetManager, id: Int) {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val done = prefs.getInt("done", 0)
            val goal = prefs.getInt("goal", 30)
            val streak = prefs.getInt("streak", 0)
            val word = prefs.getString("word", "indicate") ?: "indicate"
            val meaning = prefs.getString("meaning", "göstermek, belirtmek") ?: ""

            val views = RemoteViews(context.packageName, R.layout.widget_daily)
            views.setTextViewText(R.id.widget_progress, "$done / $goal kelime")
            views.setTextViewText(R.id.widget_streak, "$streak gün")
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
