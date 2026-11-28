package app.mindspend.mindspend

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Android Home Screen Widget reading the live Safe-to-Spend & Vault snapshot
 * pushed by Flutter's NativeHomeWidgetSyncService.
 */
class MindSpendWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.mindspend_widget_layout).apply {
                val safeToSpend = widgetData.getString("safe_to_spend_display", "\$50.00")
                val vaultCount = widgetData.getInt("active_vault_count", 0)
                val streakDays = widgetData.getInt("streak_days", 0)
                val goalTitle = widgetData.getString("dream_goal_title", "Kyoto Trip")

                setTextViewText(R.id.widget_safe_to_spend, safeToSpend)
                setTextViewText(R.id.widget_meta, "⏳ $vaultCount in Vault  •  🔥 ${streakDays}d")
                setTextViewText(R.id.widget_goal, "Funding: $goalTitle")
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
