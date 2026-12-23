// iOS Home Screen Widget (WidgetKit).
// To activate in Xcode after selecting your Signing Team:
// 1. Add App Group "group.app.dilsinavihazirlik" to Runner and the Widget Extension target.
// 2. File -> New -> Target -> Widget Extension ("DailyWidget") and replace its Swift file with this file.
import SwiftUI
import WidgetKit

struct DailyEntry: TimelineEntry {
  let date: Date
  let done: Int
  let goal: Int
  let streak: Int
  let word: String
  let meaning: String
}

struct DailyProvider: TimelineProvider {
  private func load() -> DailyEntry {
    let d = UserDefaults(suiteName: "group.app.dilsinavihazirlik") ?? UserDefaults.standard
    return DailyEntry(
      date: Date(),
      done: d.integer(forKey: "widget_done"),
      goal: max(1, d.integer(forKey: "widget_goal")),
      streak: d.integer(forKey: "widget_streak"),
      word: d.string(forKey: "widget_word") ?? "indicate",
      meaning: d.string(forKey: "widget_meaning") ?? "göstermek, belirtmek"
    )
  }

  func placeholder(in context: Context) -> DailyEntry {
    DailyEntry(date: Date(), done: 12, goal: 30, streak: 7, word: "indicate", meaning: "göstermek, belirtmek")
  }

  func getSnapshot(in context: Context, completion: @escaping (DailyEntry) -> Void) {
    completion(load())
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<DailyEntry>) -> Void) {
    let entry = load()
    let next = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date().addingTimeInterval(3600)
    completion(Timeline(entries: [entry], policy: .after(next)))
  }
}

struct DailyWidgetView: View {
  let entry: DailyEntry
  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack {
        Text("\(entry.done) / \(entry.goal)")
          .font(.caption.bold())
          .foregroundStyle(Color(red: 0.12, green: 0.43, blue: 0.96))
        Spacer()
        Text("\(entry.streak) gün")
          .font(.caption.bold())
          .foregroundStyle(.secondary)
      }
      Spacer(minLength: 2)
      Text(entry.word)
        .font(.title2.bold())
        .lineLimit(1)
        .minimumScaleFactor(0.75)
      Text(entry.meaning)
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .lineLimit(2)
    }
    .containerBackground(Color(red: 0.91, green: 0.94, blue: 0.97), for: .widget)
  }
}

@main
struct DailyWidget: Widget {
  let kind = "DailyWidget"
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: DailyProvider()) { entry in
      DailyWidgetView(entry: entry)
    }
    .configurationDisplayName("Dil Sınavı Bugün")
    .description("Günlük hedefin, serin ve günün kelimesi.")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
