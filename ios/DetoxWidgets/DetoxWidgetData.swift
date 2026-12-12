import AppIntents
import SwiftUI
import WidgetKit

enum DetoxWidgetConfig {
    static let appGroupId = "group.com.example.cite2026"
    static let motivationKind = "DetoxMotivationWidget"
    static let quoteKind = "DetoxQuoteWidget"
}

struct DetoxWidgetPalette {
    let background: Color
    let surface: Color
    let border: Color
    let primary: Color
    let accent: Color
    let success: Color
    let text: Color
    let subText: Color
    let faint: Color
    let track: Color
    let pillBackground: Color

    static func forScheme(_ colorScheme: ColorScheme) -> DetoxWidgetPalette {
        if colorScheme == .dark {
            return DetoxWidgetPalette(
                background: Color(red: 0x17 / 255, green: 0x13 / 255, blue: 0x11 / 255),
                surface: Color(red: 0x25 / 255, green: 0x1F / 255, blue: 0x1C / 255),
                border: Color(red: 0x35 / 255, green: 0x2C / 255, blue: 0x27 / 255),
                primary: Color(red: 0xEB / 255, green: 0x6B / 255, blue: 0x44 / 255),
                accent: Color(red: 0xF5 / 255, green: 0x7C / 255, blue: 0x33 / 255),
                success: Color(red: 0x58 / 255, green: 0xBA / 255, blue: 0x75 / 255),
                text: Color(red: 0xF7 / 255, green: 0xF1 / 255, blue: 0xE8 / 255),
                subText: Color(red: 0xB5 / 255, green: 0xA6 / 255, blue: 0x98 / 255),
                faint: Color(red: 0x8C / 255, green: 0x7D / 255, blue: 0x70 / 255),
                track: Color(red: 0x33 / 255, green: 0x2B / 255, blue: 0x26 / 255),
                pillBackground: Color(red: 0xF5 / 255, green: 0x7C / 255, blue: 0x33 / 255).opacity(0.16)
            )
        }
        return DetoxWidgetPalette(
            background: Color(red: 0xFF / 255, green: 0xFB / 255, blue: 0xF4 / 255),
            surface: Color.white,
            border: Color(red: 0xF3 / 255, green: 0xEA / 255, blue: 0xDF / 255),
            primary: Color(red: 0xE2 / 255, green: 0x60 / 255, blue: 0x3A / 255),
            accent: Color(red: 0xF2 / 255, green: 0x6B / 255, blue: 0x21 / 255),
            success: Color(red: 0x4F / 255, green: 0xA9 / 255, blue: 0x6A / 255),
            text: Color(red: 0x2A / 255, green: 0x21 / 255, blue: 0x1B / 255),
            subText: Color(red: 0x8A / 255, green: 0x7B / 255, blue: 0x6E / 255),
            faint: Color(red: 0xB0 / 255, green: 0xA0 / 255, blue: 0x91 / 255),
            track: Color(red: 0xF1 / 255, green: 0xE7 / 255, blue: 0xD9 / 255),
            pillBackground: Color(red: 0xF2 / 255, green: 0x6B / 255, blue: 0x21 / 255).opacity(0.12)
        )
    }
}

struct DetoxQuoteItem {
    let text: String
    let author: String
}

enum DetoxQuoteCatalog {
    static let items: [DetoxQuoteItem] = [
        DetoxQuoteItem(text: "Guard your attention; what you focus on becomes your day.", author: "Detox"),
        DetoxQuoteItem(text: "Starve your distractions and feed your focus.", author: "Detox"),
        DetoxQuoteItem(text: "Small uninterrupted blocks compound into mastery.", author: "Cal Newport"),
        DetoxQuoteItem(text: "You do not rise to your goals; you fall to your habits.", author: "James Clear"),
        DetoxQuoteItem(text: "One 25-minute session beats an hour of half-focused scrolling.", author: "Detox"),
        DetoxQuoteItem(text: "Discipline is choosing what you want most over what you want now.", author: "Abraham Lincoln"),
        DetoxQuoteItem(text: "Protect the first hour of study before checking the feed.", author: "Detox"),
        DetoxQuoteItem(text: "Depth is a superpower in an age of constant notifications.", author: "Cal Newport"),
        DetoxQuoteItem(text: "Focus is saying no to a hundred good distractions.", author: "Steve Jobs"),
        DetoxQuoteItem(text: "Show up today, even if it is just one quiet focus block.", author: "Detox"),
        DetoxQuoteItem(text: "Your future self is built in the quiet minutes nobody sees.", author: "Detox"),
        DetoxQuoteItem(text: "Do not break the chain—keep your daily streak alive.", author: "Jerry Seinfeld"),
        DetoxQuoteItem(text: "Action cures anxiety. Start the timer and begin.", author: "Detox"),
        DetoxQuoteItem(text: "Consistency beats intensity when exams are weeks away.", author: "Detox"),
        DetoxQuoteItem(text: "Lock in for one session; momentum will carry the next.", author: "Detox"),
    ]

    static func quote(for date: Date, offset: Int) -> DetoxQuoteItem {
        let dayIndex = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 0
        let count = items.count
        let idx = ((dayIndex + offset) % count + count) % count
        return items[idx]
    }
}

struct DetoxWidgetEntry: TimelineEntry {
    let date: Date
    let isSignedIn: Bool
    let todayMinutes: Int
    let dailyGoalMinutes: Int
    let todaySessions: Int
    let currentStreak: Int
    let level: Int
    let rankTitle: String
    let nextQuestTitle: String
    let nextQuestProgress: String
    let hasActiveSession: Bool
    let activePaused: Bool
    let activeTargetEndDate: Date?
    let activeRemainingLabel: String
    let quoteText: String
    let quoteAuthor: String
    let nudgeText: String

    var progress: Double {
        let safeGoal = max(1, dailyGoalMinutes)
        return min(1.0, max(0.0, Double(todayMinutes) / Double(safeGoal)))
    }

    var goalPercent: Int {
        Int((progress * 100.0).rounded())
    }

    var isGoalReached: Bool {
        todayMinutes >= max(1, dailyGoalMinutes)
    }

    var isTimerRunning: Bool {
        guard hasActiveSession, !activePaused, let endDate = activeTargetEndDate else {
            return false
        }
        return endDate > date
    }

    static func preview(now: Date = Date()) -> DetoxWidgetEntry {
        DetoxWidgetEntry(
            date: now,
            isSignedIn: true,
            todayMinutes: 45,
            dailyGoalMinutes: 60,
            todaySessions: 2,
            currentStreak: 7,
            level: 4,
            rankTitle: "Deep Thinker",
            nextQuestTitle: "Complete 2 focus sessions",
            nextQuestProgress: "1 / 2",
            hasActiveSession: false,
            activePaused: false,
            activeTargetEndDate: nil,
            activeRemainingLabel: "",
            quoteText: "Starve your distractions and feed your focus.",
            quoteAuthor: "Detox",
            nudgeText: "Only 15m left to hit today's goal"
        )
    }
}

enum DetoxWidgetStorage {
    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static func load(for date: Date) -> DetoxWidgetEntry {
        guard let defaults = UserDefaults(suiteName: DetoxWidgetConfig.appGroupId) else {
            return DetoxWidgetEntry.preview(now: date)
        }

        let todayKey = dateFormatter.string(from: date)
        let storedDateKey = defaults.string(forKey: "detox_date_key") ?? ""
        let isSameDay = storedDateKey == todayKey
        let isSignedIn = defaults.object(forKey: "detox_is_signed_in") as? Bool ?? false

        let dailyGoal = max(1, defaults.integer(forKey: "detox_daily_goal_minutes") == 0 ? 60 : defaults.integer(forKey: "detox_daily_goal_minutes"))
        let todayMinutes = (isSignedIn && isSameDay) ? max(0, defaults.integer(forKey: "detox_today_minutes")) : 0
        let todaySessions = (isSignedIn && isSameDay) ? max(0, defaults.integer(forKey: "detox_today_sessions")) : 0
        let currentStreak = isSignedIn ? max(0, defaults.integer(forKey: "detox_current_streak")) : 0
        let level = max(1, defaults.integer(forKey: "detox_level") == 0 ? 1 : defaults.integer(forKey: "detox_level"))
        let rankTitle = defaults.string(forKey: "detox_rank_title") ?? "Focus Initiate"

        let hasActive = isSignedIn && (defaults.object(forKey: "detox_has_active_session") as? Bool ?? false)
        let activePaused = defaults.object(forKey: "detox_active_paused") as? Bool ?? false
        let endMsString = defaults.string(forKey: "detox_active_target_end_ms") ?? "0"
        let endMs = Int64(endMsString) ?? 0
        let endDate: Date? = endMs > 0 ? Date(timeIntervalSince1970: TimeInterval(endMs) / 1000.0) : nil
        let activeRemainingLabel = defaults.string(forKey: "detox_active_remaining_label") ?? ""

        let quoteOffset = defaults.integer(forKey: "detox_quote_offset")
        let fallbackQuote = DetoxQuoteCatalog.quote(for: date, offset: quoteOffset)
        let storedQuote = defaults.string(forKey: "detox_quote_text")
        let storedAuthor = defaults.string(forKey: "detox_quote_author")
        let quoteText = (storedQuote?.isEmpty == false) ? storedQuote! : fallbackQuote.text
        let quoteAuthor = (storedAuthor?.isEmpty == false) ? storedAuthor! : fallbackQuote.author

        let fallbackNudge: String = {
            if !isSignedIn { return "Sign in to track streaks & daily focus" }
            if hasActive && activePaused { return "Focus timer paused — jump back in" }
            if hasActive { return "Stay locked in — focus session active" }
            if todayMinutes >= dailyGoal { return "Daily goal crushed! Keep the momentum" }
            if todayMinutes == 0 { return "Start a 25m block before scrolling" }
            return "\(dailyGoal - todayMinutes)m to go — one session closer"
        }()

        let storedNudge = defaults.string(forKey: "detox_nudge_text")
        let nudgeText = (isSameDay && storedNudge?.isEmpty == false) ? storedNudge! : fallbackNudge

        let questTitle: String = {
            if !isSignedIn { return "Sign in to start your daily quests" }
            if isSameDay, let stored = defaults.string(forKey: "detox_next_quest_title"), !stored.isEmpty {
                return stored
            }
            return "Complete a focus block today"
        }()
        let questProgress: String = {
            if isSignedIn && isSameDay, let stored = defaults.string(forKey: "detox_next_quest_progress"), !stored.isEmpty {
                return stored
            }
            return "0 / 1"
        }()

        return DetoxWidgetEntry(
            date: date,
            isSignedIn: isSignedIn,
            todayMinutes: todayMinutes,
            dailyGoalMinutes: dailyGoal,
            todaySessions: todaySessions,
            currentStreak: currentStreak,
            level: level,
            rankTitle: rankTitle,
            nextQuestTitle: questTitle,
            nextQuestProgress: questProgress,
            hasActiveSession: hasActive,
            activePaused: activePaused,
            activeTargetEndDate: endDate,
            activeRemainingLabel: activeRemainingLabel,
            quoteText: quoteText,
            quoteAuthor: quoteAuthor,
            nudgeText: nudgeText
        )
    }

    static func nextMidnight(after date: Date) -> Date {
        let startOfDay = Calendar.current.startOfDay(for: date)
        return Calendar.current.date(byAdding: .day, value: 1, to: startOfDay) ?? date.addingTimeInterval(3600)
    }
}

@available(iOS 17.0, *)
struct NextQuoteIntent: AppIntent {
    static var title: LocalizedStringResource = "Next Detox Quote"
    static var description = IntentDescription("Cycles to the next motivational quote on your Detox widget.")

    func perform() async throws -> some IntentResult {
        if let defaults = UserDefaults(suiteName: DetoxWidgetConfig.appGroupId) {
            let nextOffset = defaults.integer(forKey: "detox_quote_offset") + 1
            let quote = DetoxQuoteCatalog.quote(for: Date(), offset: nextOffset)
            defaults.set(nextOffset, forKey: "detox_quote_offset")
            defaults.set(quote.text, forKey: "detox_quote_text")
            defaults.set(quote.author, forKey: "detox_quote_author")
            defaults.synchronize()
        }
        WidgetCenter.shared.reloadTimelines(ofKind: DetoxWidgetConfig.quoteKind)
        return .result()
    }
}

extension View {
    @ViewBuilder
    func detoxWidgetBackground(_ color: Color) -> some View {
        if #available(iOS 17.0, *) {
            containerBackground(color, for: .widget)
        } else {
            background(color)
        }
    }
}
