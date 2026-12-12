import SwiftUI
import WidgetKit

struct DetoxQuoteProvider: TimelineProvider {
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
        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
    }
}

struct DetoxQuoteWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var colorScheme

    let entry: DetoxWidgetEntry

    var body: some View {
        let palette = DetoxWidgetPalette.forScheme(colorScheme)
        Group {
            if #available(iOS 16.0, *), family == .accessoryRectangular {
                lockScreenBody
            } else {
                mediumBody(palette: palette)
            }
        }
        .widgetURL(URL(string: "detox://focus?homeWidget"))
        .detoxWidgetBackground(palette.background)
    }

    private func mediumBody(palette: DetoxWidgetPalette) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text("DAILY DETOX")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.0)
                    .foregroundColor(palette.accent)
                Spacer()
                Text("\(entry.currentStreak)d streak")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(palette.subText)
                if #available(iOS 17.0, *) {
                    Button(intent: NextQuoteIntent()) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(palette.subText)
                            .frame(width: 24, height: 24)
                            .background(palette.surface)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(palette.border, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }

            Spacer(minLength: 0)

            Text("“\(entry.quoteText)”")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(palette.text)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)

            Text("— \(entry.quoteAuthor)")
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(palette.subText)

            Spacer(minLength: 0)

            HStack {
                Text(entry.nextQuestTitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(palette.text)
                    .lineLimit(1)
                Spacer(minLength: 8)
                Text(entry.nextQuestProgress)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(palette.accent)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(palette.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(palette.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
        .padding(14)
    }

    @available(iOS 16.0, *)
    private var lockScreenBody: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 11, weight: .bold))
                Text("\(entry.currentStreak)d · \(entry.todayMinutes)/\(entry.dailyGoalMinutes)m")
                    .font(.system(size: 12, weight: .bold))
            }
            Text(entry.nudgeText)
                .font(.system(size: 11))
                .lineLimit(2)
        }
    }
}

struct DetoxQuoteWidget: Widget {
    let kind: String = DetoxWidgetConfig.quoteKind

    private var supportedFamiliesList: [WidgetFamily] {
        if #available(iOS 16.0, *) {
            return [.systemMedium, .accessoryRectangular]
        }
        return [.systemMedium]
    }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DetoxQuoteProvider()) { entry in
            DetoxQuoteWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Daily Quote & Quest")
        .description("Daily focus quote, next study quest, and Lock Screen streak progress.")
        .supportedFamilies(supportedFamiliesList)
    }
}
