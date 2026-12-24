// iOS Home Screen & Lock Screen Widget (WidgetKit).
// The app writes the values into the App Group "group.app.dilsinavihazirlik" (AppDelegate.swift).
import SwiftUI
import WidgetKit

/// What the widget shows on one calendar day. The app writes the coming days in advance,
/// so the widget turns the page at midnight without the app being opened.
struct Day: Decodable {
  var day = 0
  var done = 0
  var goal = 30
  var streak = 0
  var word = "ubiquitous"
  var meaning = "her yerde bulunan, yaygın"
}

struct DailyEntry: TimelineEntry {
  let date: Date
  let today: Day
  let exam: String
  let lasting: Int
  let english: Bool

  var done: Int { today.done }
  var goal: Int { max(1, today.goal) }
  var streak: Int { today.streak }
  var word: String { today.word }
  var meaning: String { today.meaning }
  var progress: Double { min(1, max(0, Double(done) / Double(goal))) }

  var days: String { english ? "\(streak) d" : "\(streak) gün" }
  var percent: String {
    let value = Int((progress * 100).rounded())
    return english ? "\(value)%" : "%\(value)"
  }

  func text(_ turkish: String, _ englishText: String) -> String { english ? englishText : turkish }
}

struct DailyProvider: TimelineProvider {
  /// One entry per known day, from today on. Never empty.
  private func entries() -> [DailyEntry] {
    let store = UserDefaults(suiteName: "group.app.dilsinavihazirlik") ?? .standard
    let known = store.string(forKey: "widget_days").flatMap { try? JSONDecoder().decode([Day].self, from: Data($0.utf8)) } ?? []

    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = .current
    let now = Date(), midnight = calendar.startOfDay(for: now)
    let today = Int(((midnight.timeIntervalSince1970 + Double(TimeZone.current.secondsFromGMT(for: midnight))) / 86400).rounded())

    func entry(_ day: Day, at date: Date) -> DailyEntry {
      DailyEntry(
        date: date,
        today: day,
        exam: store.string(forKey: "widget_exam") ?? "YDS",
        lasting: store.integer(forKey: "widget_lasting"),
        english: store.bool(forKey: "widget_english")
      )
    }
    let current = known.last { $0.day <= today } ?? known.first ?? Day()
    return [entry(current, at: now)] + known.filter { $0.day > today }.compactMap { day in
      calendar.date(byAdding: .day, value: day.day - today, to: midnight).map { entry(day, at: $0) }
    }
  }

  func placeholder(in context: Context) -> DailyEntry {
    DailyEntry(date: Date(), today: Day(done: 18, streak: 11), exam: "YDS", lasting: 84, english: false)
  }

  func getSnapshot(in context: Context, completion: @escaping (DailyEntry) -> Void) {
    completion(entries()[0])
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<DailyEntry>) -> Void) {
    completion(Timeline(entries: entries(), policy: .atEnd))
  }
}

private struct ProgressRing: View {
  let progress: Double
  let lineWidth: CGFloat
  let dark: Bool

  var body: some View {
    ZStack {
      Circle()
        .stroke(dark ? Color.white.opacity(0.14) : Color.black.opacity(0.09), lineWidth: lineWidth)
      Circle()
        .trim(from: 0, to: max(0.05, progress))
        .stroke(
          AngularGradient(
            gradient: Gradient(colors: [
              Color(red: 1.0, green: 0.58, blue: 0.10),
              Color(red: 0.17, green: 0.61, blue: 1.0),
              Color(red: 0.08, green: 0.46, blue: 0.91),
            ]),
            center: .center,
            startAngle: .degrees(-90),
            endAngle: .degrees(270)
          ),
          style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
        )
        .rotationEffect(.degrees(-90))
    }
  }
}

struct DailyWidgetView: View {
  @Environment(\.widgetFamily) private var family
  @Environment(\.colorScheme) private var scheme
  let entry: DailyEntry

  private var dark: Bool { scheme == .dark }
  private var ink: Color { dark ? Color(red: 0.97, green: 0.98, blue: 0.99) : Color(red: 0.09, green: 0.09, blue: 0.09) }
  private var sub: Color { dark ? Color(red: 0.65, green: 0.69, blue: 0.75) : Color(red: 0.42, green: 0.41, blue: 0.40) }
  private var clay: Color { Color(red: 0.85, green: 0.47, blue: 0.34) }
  private var cobalt: Color { dark ? Color(red: 0.58, green: 0.77, blue: 0.99) : Color(red: 0.12, green: 0.43, blue: 0.96) }

  private var bgGradient: LinearGradient {
    LinearGradient(
      colors: dark
        ? [Color(red: 0.10, green: 0.11, blue: 0.13), Color(red: 0.14, green: 0.15, blue: 0.19)]
        : [Color(red: 1.0, green: 0.98, blue: 0.96), Color(red: 0.95, green: 0.96, blue: 0.99)],
      startPoint: .topLeading,
      endPoint: .bottomTrailing
    )
  }

  var body: some View {
    switch family {
    case .systemMedium:
      mediumView
        .containerBackground(bgGradient, for: .widget)
    case .accessoryCircular:
      if #available(iOS 16.0, *) {
        ZStack {
          AccessoryWidgetBackground()
          ProgressRing(progress: entry.progress, lineWidth: 5, dark: true)
            .padding(4)
          VStack(spacing: -2) {
            Text("\(entry.done)")
              .font(.system(size: 14, weight: .heavy, design: .rounded))
            Text("/\(entry.goal)")
              .font(.system(size: 8.5, weight: .semibold, design: .rounded))
              .opacity(0.75)
          }
        }
        .containerBackground(.clear, for: .widget)
      } else {
        smallView.containerBackground(bgGradient, for: .widget)
      }
    case .accessoryRectangular:
      if #available(iOS 16.0, *) {
        VStack(alignment: .leading, spacing: 2) {
          HStack(spacing: 4) {
            Image(systemName: "flame.fill")
              .font(.system(size: 10, weight: .bold))
            Text("\(entry.days) · \(entry.done)/\(entry.goal)")
              .font(.system(size: 11, weight: .bold, design: .rounded))
          }
          .opacity(0.85)
          Text(entry.word)
            .font(.system(size: 15, weight: .heavy, design: .rounded))
            .lineLimit(1)
          Text(entry.meaning)
            .font(.system(size: 11, weight: .medium))
            .lineLimit(1)
            .opacity(0.8)
        }
        .containerBackground(.clear, for: .widget)
      } else {
        smallView.containerBackground(bgGradient, for: .widget)
      }
    default:
      smallView
        .containerBackground(bgGradient, for: .widget)
    }
  }

  private var smallView: some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack(alignment: .top) {
        ZStack {
          ProgressRing(progress: entry.progress, lineWidth: 5.5, dark: dark)
            .frame(width: 46, height: 46)
          Text(entry.percent)
            .font(.system(size: 11, weight: .heavy, design: .rounded))
            .foregroundStyle(ink)
        }
        Spacer()
        HStack(spacing: 3) {
          Image(systemName: "flame.fill")
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(Color(red: 1.0, green: 0.48, blue: 0.0))
          Text("\(entry.streak)")
            .font(.system(size: 12, weight: .heavy, design: .rounded))
            .foregroundStyle(dark ? Color(red: 1.0, green: 0.75, blue: 0.45) : Color(red: 0.78, green: 0.33, blue: 0.03))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(red: 1.0, green: 0.58, blue: 0.10).opacity(dark ? 0.22 : 0.15))
        .clipShape(Capsule())
      }
      Spacer(minLength: 2)
      Text("\(entry.done)/\(entry.goal) \(entry.text("kelime", "words")) · \(entry.exam)")
        .font(.system(size: 10.5, weight: .bold, design: .rounded))
        .foregroundStyle(clay)
        .lineLimit(1)
      Text(entry.word)
        .font(.system(size: 17, weight: .heavy, design: .rounded))
        .foregroundStyle(ink)
        .lineLimit(1)
        .minimumScaleFactor(0.75)
      Text(entry.meaning)
        .font(.system(size: 12, weight: .medium))
        .foregroundStyle(sub)
        .lineLimit(2)
    }
  }

  private var mediumView: some View {
    HStack(spacing: 14) {
      VStack(spacing: 8) {
        ZStack {
          ProgressRing(progress: entry.progress, lineWidth: 7.5, dark: dark)
            .frame(width: 82, height: 82)
          VStack(spacing: 0) {
            Text("\(entry.done)/\(entry.goal)")
              .font(.system(size: 16, weight: .heavy, design: .rounded))
              .foregroundStyle(ink)
            Text(entry.text("bugün", "today"))
              .font(.system(size: 10.5, weight: .semibold))
              .foregroundStyle(sub)
          }
        }
        HStack(spacing: 4) {
          Image(systemName: "flame.fill")
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(Color(red: 1.0, green: 0.48, blue: 0.0))
          Text(entry.days)
            .font(.system(size: 11.5, weight: .bold, design: .rounded))
            .foregroundStyle(dark ? Color(red: 1.0, green: 0.75, blue: 0.45) : Color(red: 0.78, green: 0.33, blue: 0.03))
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(Color(red: 1.0, green: 0.58, blue: 0.10).opacity(dark ? 0.22 : 0.15))
        .clipShape(Capsule())
      }
      .frame(width: 108)

      VStack(alignment: .leading, spacing: 8) {
        HStack {
          Text(entry.exam)
            .font(.system(size: 12.5, weight: .heavy, design: .rounded))
            .foregroundStyle(ink)
            .lineLimit(1)
          Spacer()
          Text("\(entry.lasting) \(entry.text("kalıcı", "mastered"))")
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundStyle(cobalt)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(cobalt.opacity(dark ? 0.2 : 0.12))
            .clipShape(Capsule())
        }

        VStack(alignment: .leading, spacing: 3) {
          Text(entry.text("GÜNÜN KELİMESİ", "WORD OF THE DAY"))
            .font(.system(size: 9.5, weight: .heavy, design: .rounded))
            .tracking(0.6)
            .foregroundStyle(clay)
          Text(entry.word)
            .font(.system(size: 18, weight: .heavy, design: .rounded))
            .foregroundStyle(ink)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
          Text(entry.meaning)
            .font(.system(size: 12.5, weight: .medium))
            .foregroundStyle(sub)
            .lineLimit(2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(11)
        .background(dark ? Color.white.opacity(0.08) : Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
          RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(dark ? Color.white.opacity(0.12) : Color.black.opacity(0.06), lineWidth: 1)
        )
      }
    }
  }
}

@main
struct DailyWidget: Widget {
  let kind = "DailyWidget"

  private var families: [WidgetFamily] {
    if #available(iOS 16.0, *) {
      return [.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular]
    }
    return [.systemSmall, .systemMedium]
  }

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: DailyProvider()) { entry in
      DailyWidgetView(entry: entry)
    }
    .configurationDisplayName("Dil Sınavı Bugün")
    .description("Günlük ilerleme halkan, çalışma serin, kalıcı kelime sayın ve günün kelimesi.")
    .supportedFamilies(families)
  }
}
