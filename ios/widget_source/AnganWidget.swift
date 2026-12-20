// Tulsi Angan home-screen widget.
//
// Add this file to the TodayWidget extension target (it shares the App
// Group). The app draws the plant into an image whenever an act is done
// and writes its path, the plant's name and today's status.

import SwiftUI
import WidgetKit
import UIKit

private let anganGroup = "group.com.rvastrovastu.rvAstroVastu"

struct AnganEntry: TimelineEntry {
    let date: Date
    let image: UIImage?
    let title: String
    let status: String
}

struct AnganProvider: TimelineProvider {
    func placeholder(in context: Context) -> AnganEntry {
        AnganEntry(date: Date(), image: nil, title: "Tulsi Angan", status: "2 of 3 done today")
    }

    func getSnapshot(in context: Context, completion: @escaping (AnganEntry) -> Void) {
        completion(load())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AnganEntry>) -> Void) {
        // The app asks WidgetKit to reload whenever the angan changes.
        completion(Timeline(entries: [load()], policy: .never))
    }

    private func load() -> AnganEntry {
        let prefs = UserDefaults(suiteName: anganGroup)
        let image = prefs?.string(forKey: "angan_image").flatMap { UIImage(contentsOfFile: $0) }
        return AnganEntry(
            date: Date(),
            image: image,
            title: prefs?.string(forKey: "angan_title") ?? "Tulsi Angan",
            status: prefs?.string(forKey: "angan_status") ?? "Open RV Astro Vastu to see your plant."
        )
    }
}

private let anganNight = Color(red: 13 / 255, green: 16 / 255, blue: 51 / 255)
private let anganGold = Color(red: 247 / 255, green: 207 / 255, blue: 120 / 255)

struct AnganWidgetView: View {
    var entry: AnganEntry

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if let image = entry.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            }
            LinearGradient(
                colors: [.clear, .black.opacity(0.75)],
                startPoint: .center,
                endPoint: .bottom
            )
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.title)
                    .font(.caption)
                    .bold()
                    .foregroundColor(anganGold)
                    .lineLimit(1)
                Text(entry.status)
                    .font(.caption2)
                    .foregroundColor(.white)
                    .lineLimit(2)
            }
            .padding(10)
        }
        .anganBackground(anganNight)
    }
}

private extension View {
    @ViewBuilder
    func anganBackground(_ color: Color) -> some View {
        if #available(iOS 17.0, *) {
            containerBackground(color, for: .widget)
        } else {
            background(color)
        }
    }
}

struct AnganWidget: Widget {
    let kind = "AnganWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AnganProvider()) { entry in
            AnganWidgetView(entry: entry)
        }
        .configurationDisplayName("Tulsi Angan")
        .description("Your plant, the diya and how today is going.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabledIfAvailable()
    }
}

private extension WidgetConfiguration {
    func contentMarginsDisabledIfAvailable() -> some WidgetConfiguration {
        if #available(iOSApplicationExtension 17.0, *) {
            return self.contentMarginsDisabled()
        }
        return self
    }
}
