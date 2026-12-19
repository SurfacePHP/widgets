import Foundation
import WidgetKit

@objc(SurfaceWidgetsHandler)
public final class Bridge: NSObject {
    @objc(performOperation:arguments:completion:)
    public static func perform(_ op: String, arguments: NSDictionary, completion: @escaping (Any?, String?) -> Void) {
        guard op == "update", let title = arguments["title"] as? String, let body = arguments["body"] as? String,
              !title.isEmpty, title.utf8.count <= 120, body.utf8.count <= 1024,
              let store = WidgetData.store else { completion(nil, "widget_unavailable"); return }
        store.set(["title": title, "body": body], forKey: WidgetData.kind)
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetData.kind)
        completion(true, nil)
    }
}
