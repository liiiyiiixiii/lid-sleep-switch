import Foundation

/// Bundle metadata with a sensible fallback for `swift run`.
enum AppInfo {
    static var version: String {
        guard
            let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString")
                as? String,
            !version.isEmpty
        else {
            return "dev"
        }
        return version
    }
}
