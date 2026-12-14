import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panel: LidSleepPanelController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        MainMenu.install()
        let panel = LidSleepPanelController()
        self.panel = panel
        panel.show()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        true
    }
}
