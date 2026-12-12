package com.example.cite_2026.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import com.example.cite_2026.MainActivity
import com.example.cite_2026.R
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class DetoxQuoteWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val snapshot = DetoxWidgetStorage.read(widgetData)

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_detox_quote)

            views.setTextViewText(R.id.tv_quote_streak, "${snapshot.currentStreak}d streak")
            views.setTextViewText(R.id.tv_quote_text, "“${snapshot.quoteText}”")
            views.setTextViewText(R.id.tv_quote_author, "— ${snapshot.quoteAuthor}")
            views.setTextViewText(R.id.tv_quest_title, snapshot.nextQuestTitle)
            views.setTextViewText(R.id.tv_quest_progress, snapshot.nextQuestProgress)

            val launchIntent = HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse("detox://focus?homeWidget"),
            )
            val shuffleIntent = HomeWidgetBackgroundIntent.getBroadcast(
                context,
                Uri.parse("detox://shuffle_quote"),
            )

            views.setOnClickPendingIntent(R.id.widget_quote_root, launchIntent)
            views.setOnClickPendingIntent(R.id.btn_shuffle_quote, shuffleIntent)

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
