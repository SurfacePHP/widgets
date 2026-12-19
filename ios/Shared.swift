import Foundation

enum WidgetData {
    static let kind = "SurfaceTextWidget"
    static var store: UserDefaults? {
        guard let group = Bundle.main.object(forInfoDictionaryKey: "SurfaceWidgetGroup") as? String,
              FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) != nil
        else { return nil }
        return UserDefaults(suiteName: group)
    }
}
