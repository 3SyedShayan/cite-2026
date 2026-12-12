package com.example.cite_2026.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import com.example.cite_2026.MainActivity
import com.example.cite_2026.R
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class DetoxMotivationWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val snapshot = DetoxWidgetStorage.read(widgetData)

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_detox_motivation)

            views.setTextViewText(R.id.tv_streak, "${snapshot.currentStreak}d")
            views.setViewVisibility(
                R.id.iv_flame,
                if (snapshot.currentStreak > 1) View.VISIBLE else View.GONE,
            )
            views.setTextViewText(R.id.tv_level, "Lv.${snapshot.level}")

            views.setTextViewText(R.id.tv_minutes, "${snapshot.todayMinutes}")
            views.setTextViewText(R.id.tv_goal, "/ ${snapshot.dailyGoalMinutes} min")
            views.setTextViewText(R.id.tv_percent, "${snapshot.goalPercent}%")

            if (snapshot.isGoalReached) {
                views.setViewVisibility(R.id.progress_goal, View.GONE)
                views.setViewVisibility(R.id.progress_goal_done, View.VISIBLE)
                views.setProgressBar(R.id.progress_goal_done, 100, 100, false)
            } else {
                views.setViewVisibility(R.id.progress_goal, View.VISIBLE)
                views.setViewVisibility(R.id.progress_goal_done, View.GONE)
                views.setProgressBar(R.id.progress_goal, 100, snapshot.goalPercent, false)
            }

            val nudgeDisplay = if (snapshot.hasActiveSession && snapshot.activeRemainingLabel.isNotBlank()) {
                val status = if (snapshot.activePaused) "Paused" else "Focusing"
                "$status · ${snapshot.activeRemainingLabel} left"
            } else {
                snapshot.nudgeText
            }
            views.setTextViewText(R.id.tv_nudge, nudgeDisplay)
            views.setTextViewText(
                R.id.btn_focus,
                when {
                    !snapshot.isSignedIn -> "Sign In"
                    snapshot.hasActiveSession -> "Timer →"
                    else -> "Focus →"
                },
            )

            val focusPendingIntent = HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse("detox://focus?homeWidget"),
            )
            val progressPendingIntent = HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse("detox://progress?homeWidget"),
            )

            views.setOnClickPendingIntent(R.id.widget_root, focusPendingIntent)
            views.setOnClickPendingIntent(R.id.btn_focus, focusPendingIntent)
            views.setOnClickPendingIntent(R.id.stats_container, progressPendingIntent)

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
