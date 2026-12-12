package com.example.cite_2026.widgets

import android.content.SharedPreferences
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlin.math.max
import kotlin.math.min

internal data class DetoxWidgetSnapshot(
    val isSignedIn: Boolean,
    val todayMinutes: Int,
    val dailyGoalMinutes: Int,
    val todaySessions: Int,
    val currentStreak: Int,
    val level: Int,
    val nextQuestTitle: String,
    val nextQuestProgress: String,
    val hasActiveSession: Boolean,
    val activePaused: Boolean,
    val activeTargetEndMs: Long,
    val activeRemainingLabel: String,
    val quoteText: String,
    val quoteAuthor: String,
    val nudgeText: String,
) {
    val goalPercent: Int
        get() {
            val safeGoal = max(1, dailyGoalMinutes)
            return min(100, max(0, ((todayMinutes * 100f) / safeGoal).toInt()))
        }

    val isGoalReached: Boolean
        get() = todayMinutes >= max(1, dailyGoalMinutes)
}

internal object DetoxWidgetStorage {
    private val defaultQuotes = listOf(
        "Guard your attention; what you focus on becomes your day." to "Detox",
        "Starve your distractions and feed your focus." to "Detox",
        "Small uninterrupted blocks compound into mastery." to "Cal Newport",
        "You do not rise to your goals; you fall to your habits." to "James Clear",
        "One 25-minute session beats an hour of half-focused scrolling." to "Detox",
        "Action cures anxiety. Start the timer and begin." to "Detox",
    )

    fun read(prefs: SharedPreferences): DetoxWidgetSnapshot {
        val todayKey = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val storedDateKey = readString(prefs, "detox_date_key", "")
        val isSignedIn = readBool(prefs, "detox_is_signed_in", false)
        val isSameDay = storedDateKey == todayKey

        val dailyGoal = max(1, readInt(prefs, "detox_daily_goal_minutes", 60))
        val todayMinutes = if (isSignedIn && isSameDay) {
            max(0, readInt(prefs, "detox_today_minutes", 0))
        } else {
            0
        }
        val todaySessions = if (isSignedIn && isSameDay) {
            max(0, readInt(prefs, "detox_today_sessions", 0))
        } else {
            0
        }
        val currentStreak = if (isSignedIn) {
            max(0, readInt(prefs, "detox_current_streak", 0))
        } else {
            0
        }
        val level = max(1, readInt(prefs, "detox_level", 1))
        val hasActive = isSignedIn && readBool(prefs, "detox_has_active_session", false)
        val activePaused = readBool(prefs, "detox_active_paused", false)
        val activeTargetEndMs = readLongString(prefs, "detox_active_target_end_ms")
        val activeRemainingLabel = readString(prefs, "detox_active_remaining_label", "")

        val fallbackQuote = defaultQuotes[Math.abs(todayKey.hashCode()) % defaultQuotes.size]
        val quoteText = readString(prefs, "detox_quote_text", fallbackQuote.first)
            .ifBlank { fallbackQuote.first }
        val quoteAuthor = readString(prefs, "detox_quote_author", fallbackQuote.second)
            .ifBlank { fallbackQuote.second }

        val defaultNudge = when {
            !isSignedIn -> "Sign in to track streaks & daily focus"
            hasActive && activePaused -> "Focus timer paused — jump back in"
            hasActive -> "Stay locked in — focus session active"
            todayMinutes >= dailyGoal -> "Daily goal crushed! Keep the momentum"
            todayMinutes == 0 -> "Start a 25m block before scrolling"
            else -> "${dailyGoal - todayMinutes}m to go — one session closer"
        }
        val nudgeText = if (isSameDay) {
            readString(prefs, "detox_nudge_text", defaultNudge).ifBlank { defaultNudge }
        } else {
            defaultNudge
        }

        val questTitle = if (isSignedIn && isSameDay) {
            readString(prefs, "detox_next_quest_title", "Complete a focus block today")
                .ifBlank { "Complete a focus block today" }
        } else if (isSignedIn) {
            "Start today's first focus session"
        } else {
            "Sign in to start your daily quests"
        }
        val questProgress = if (isSignedIn && isSameDay) {
            readString(prefs, "detox_next_quest_progress", "0 / 1").ifBlank { "0 / 1" }
        } else {
            "0 / 1"
        }

        return DetoxWidgetSnapshot(
            isSignedIn = isSignedIn,
            todayMinutes = todayMinutes,
            dailyGoalMinutes = dailyGoal,
            todaySessions = todaySessions,
            currentStreak = currentStreak,
            level = level,
            nextQuestTitle = questTitle,
            nextQuestProgress = questProgress,
            hasActiveSession = hasActive,
            activePaused = activePaused,
            activeTargetEndMs = activeTargetEndMs,
            activeRemainingLabel = activeRemainingLabel,
            quoteText = quoteText,
            quoteAuthor = quoteAuthor,
            nudgeText = nudgeText,
        )
    }

    private fun readInt(prefs: SharedPreferences, key: String, fallback: Int): Int {
        val raw = prefs.all[key] ?: return fallback
        return when (raw) {
            is Number -> raw.toInt()
            is String -> raw.toIntOrNull() ?: fallback
            else -> fallback
        }
    }

    private fun readLongString(prefs: SharedPreferences, key: String): Long {
        val raw = prefs.all[key] ?: return 0L
        return when (raw) {
            is Number -> raw.toLong()
            is String -> raw.toLongOrNull() ?: 0L
            else -> 0L
        }
    }

    private fun readBool(prefs: SharedPreferences, key: String, fallback: Boolean): Boolean {
        val raw = prefs.all[key] ?: return fallback
        return when (raw) {
            is Boolean -> raw
            is String -> raw.toBooleanStrictOrNull() ?: fallback
            else -> fallback
        }
    }

    private fun readString(prefs: SharedPreferences, key: String, fallback: String): String {
        val raw = prefs.all[key] ?: return fallback
        return raw as? String ?: fallback
    }
}
