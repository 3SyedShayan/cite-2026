import SwiftUI
import WidgetKit

struct DetoxMotivationProvider: TimelineProvider {
    func placeholder(in context: Context) -> DetoxWidgetEntry {
        DetoxWidgetEntry.preview()
    }

    func getSnapshot(in context: Context, completion: @escaping (DetoxWidgetEntry) -> Void) {
        if context.isPreview {
            completion(DetoxWidgetEntry.preview())
        } else {
            completion(DetoxWidgetStorage.load(for: Date()))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DetoxWidgetEntry>) -> Void) {
        let now = Date()
        let entry = DetoxWidgetStorage.load(for: now)
        let nextMidnight = DetoxWidgetStorage.nextMidnight(after: now)
        let refreshDate: Date = {
            if let endDate = entry.activeTargetEndDate, !entry.activePaused, endDate > now, endDate < nextMidnight {
                return endDate
            }
            return nextMidnight
        }()
        completion(Timeline(entries: [entry], policy: .after(refreshDate)))
    }
}

struct DetoxMotivationWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var colorScheme

    let entry: DetoxWidgetEntry

    var body: some View {
        let palette = DetoxWidgetPalette.forScheme(colorScheme)
        Group {
            if family == .systemSmall {
                smallBody(palette: palette)
            } else {
                mediumBody(palette: palette)
            }
        }
        .widgetURL(URL(string: "detox://focus?homeWidget"))
        .detoxWidgetBackground(palette.background)
    }

    private func smallBody(palette: DetoxWidgetPalette) -> some View {
        let barColor = entry.isGoalReached ? palette.success : palette.accent

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("FOCUS")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.8)
                    .foregroundColor(palette.faint)
                Spacer()
                HStack(spacing: 3) {
                    if entry.currentStreak > 1 {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(palette.accent)
                    }
                    Text("\(entry.currentStreak)d")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(palette.accent)
                }
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(palette.pillBackground)
                .clipShape(Capsule())
            }

            Spacer(minLength: 2)

            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text("\(entry.todayMinutes)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(palette.text)
                Text("/ \(entry.dailyGoalMinutes)m")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(palette.subText)
                Spacer()
                Text("\(entry.goalPercent)%")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(barColor)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(palette.track)
                        .frame(height: 6)
                    Capsule()
                        .fill(barColor)
                        .frame(width: max(6, geo.size.width * entry.progress), height: 6)
                }
            }
            .frame(height: 6)

            if entry.isTimerRunning, let endDate = entry.activeTargetEndDate {
                HStack(spacing: 4) {
                    Circle()
                        .fill(palette.primary)
                        .frame(width: 6, height: 6)
                    Text(endDate, style: .timer)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(palette.primary)
                }
            } else {
                Text(entry.nudgeText)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(palette.subText)
                    .lineLimit(2)
            }
        }
        .padding(14)
    }

    private func mediumBody(palette: DetoxWidgetPalette) -> some View {
        let barColor = entry.isGoalReached ? palette.success : palette.accent

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Text("TODAY'S STUDY GOAL")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.0)
                    .foregroundColor(palette.faint)
                Spacer()
                HStack(spacing: 3) {
                    if entry.currentStreak > 1 {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(palette.accent)
                    }
                    Text("\(entry.currentStreak)d streak")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(palette.accent)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(palette.pillBackground)
                .clipShape(Capsule())

                Text("Lv.\(entry.level)")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(palette.subText)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(palette.surface)
                    .overlay(
                        Capsule().stroke(palette.border, lineWidth: 1)
                    )
                    .clipShape(Capsule())
            }

            Link(destination: URL(string: "detox://progress?homeWidget")!) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(entry.todayMinutes)")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(palette.text)
                        Text("/ \(entry.dailyGoalMinutes) min")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(palette.subText)
                        Spacer()
                        Text("\(entry.goalPercent)%")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(barColor)
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(palette.track)
                                .frame(height: 7)
                            Capsule()
                                .fill(barColor)
                                .frame(width: max(7, geo.size.width * entry.progress), height: 7)
                        }
                    }
                    .frame(height: 7)
                }
            }

            HStack(alignment: .center, spacing: 8) {
                if entry.isTimerRunning, let endDate = entry.activeTargetEndDate {
                    HStack(spacing: 5) {
                        Image(systemName: "timer")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(palette.primary)
                        Text("Focusing ·")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(palette.subText)
                        Text(endDate, style: .timer)
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(palette.primary)
                    }
                } else {
                    Text(entry.nudgeText)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(palette.subText)
                        .lineLimit(2)
                }

                Spacer()

                Text(entry.isSignedIn ? (entry.hasActiveSession ? "Timer →" : "Focus →") : "Sign In")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(palette.primary)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .padding(14)
    }
}

struct DetoxMotivationWidget: Widget {
    let kind: String = DetoxWidgetConfig.motivationKind

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DetoxMotivationProvider()) { entry in
            DetoxMotivationWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Daily Focus & Streak")
        .description("Keep your daily study goal, active streak, and quick Focus launcher on your Home Screen.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
