/// Every user-visible string the app uses.
///
/// The UI resolves these through `Localizable.strings` so the key list is the
/// contract shared by the app and the localization audit in `LidSleepChecks`.
public enum L10nKey: String, CaseIterable, Sendable {
    case appName = "app.name"
    case windowTitleDefault = "window.title.default"
    case windowTitleAwake = "window.title.awake"
    case modeDefaultTitle = "mode.default.title"
    case modeDefaultCaption = "mode.default.caption"
    case modeAwakeTitle = "mode.awake.title"
    case modeAwakeCaption = "mode.awake.caption"
    case switchLabel = "switch.label"
    case hintAuthorization = "hint.authorization"
    case statusWaiting = "status.waiting"
    case statusCancelled = "status.cancelled"
    case statusSwitchedDefault = "status.switched.default"
    case statusSwitchedAwake = "status.switched.awake"
    case errorReadFailedTitle = "error.readFailed.title"
    case errorReadFailedBody = "error.readFailed.body"
    case buttonClose = "button.close"
    case accessibilitySwitch = "accessibility.switch"
    case menuAbout = "menu.about"
    case menuHide = "menu.hide"
    case menuQuit = "menu.quit"
    case menuWindow = "menu.window"
    case menuClose = "menu.close"

    /// English copy, also used as the fallback when a translation is missing.
    public var english: String {
        switch self {
        case .appName: return "Lid Sleep Switch"
        case .windowTitleDefault: return "Lid Sleep Switch — Sleep on lid close"
        case .windowTitleAwake: return "Lid Sleep Switch — Stay awake with lid closed"
        case .modeDefaultTitle: return "Sleep on lid close"
        case .modeDefaultCaption:
            return "Default mode. Closing the lid puts this Mac to sleep to save power."
        case .modeAwakeTitle: return "Stay awake with lid closed"
        case .modeAwakeCaption:
            return
                "The Mac keeps running with the lid closed — downloads, proxies and remote sessions stay connected."
        case .switchLabel: return "Sleep on lid close (default)"
        case .hintAuthorization: return "Touch ID or your login password is required to switch."
        case .statusWaiting: return "Waiting for system authorization…"
        case .statusCancelled: return "Authorization canceled — nothing changed."
        case .statusSwitchedDefault: return "Switched to sleep on lid close (default)."
        case .statusSwitchedAwake: return "Switched to stay awake with lid closed."
        case .errorReadFailedTitle: return "Can't read power settings"
        case .errorReadFailedBody:
            return "Reading `pmset -g` failed. Reopen the app, or check the setting in Terminal."
        case .buttonClose: return "Close"
        case .accessibilitySwitch: return "Sleep on lid close"
        case .menuAbout: return "About Lid Sleep Switch"
        case .menuHide: return "Hide Lid Sleep Switch"
        case .menuQuit: return "Quit Lid Sleep Switch"
        case .menuWindow: return "Window"
        case .menuClose: return "Close"
        }
    }
}
