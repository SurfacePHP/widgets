import WidgetKit
import SwiftUI

struct Entry: TimelineEntry {
    let date = Date()
    let title: String
    let body: String
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry { Entry(title: "Today", body: "Three tasks left") }
    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        let data = WidgetData.store?.dictionary(forKey: WidgetData.kind)
        completion(Entry(title: data?["title"] as? String ?? "Widget", body: data?["body"] as? String ?? ""))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        getSnapshot(in: context) { completion(Timeline(entries: [$0], policy: .never)) }
    }
}

@main struct SurfaceTextWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetData.kind, provider: Provider()) { entry in
            VStack(alignment: .leading) {
                Text(entry.title).font(.headline)
                Text(entry.body).font(.body)
            }.containerBackground(.background, for: .widget)
        }.configurationDisplayName("Status").description("Latest update from the app.")
    }
}
