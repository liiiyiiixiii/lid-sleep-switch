/// The exact commands used to read and change the lid-sleep setting.
public enum LidSwitchCommand {
    public static let pmsetPath = "/usr/bin/pmset"
    public static let osascriptPath = "/usr/bin/osascript"

    /// Arguments for `pmset`, e.g. `["-a", "disablesleep", "1"]`.
    public static func pmsetArguments(for mode: LidSleepMode) -> [String] {
        ["-a", "disablesleep", mode.sleepDisabled ? "1" : "0"]
    }

    /// The shell invocation wrapped by `do shell script`, e.g.
    /// `/usr/bin/pmset -a disablesleep 1`.
    public static func shellInvocation(for mode: LidSleepMode) -> String {
        ([pmsetPath] + pmsetArguments(for: mode)).joined(separator: " ")
    }

    /// AppleScript that asks macOS for administrator privileges and then runs
    /// the `pmset` invocation. This is what triggers the Touch ID / password
    /// sheet; no password is ever handled by this app.
    public static func appleScript(for mode: LidSleepMode) -> String {
        "do shell script \"\(shellInvocation(for: mode))\" with administrator privileges"
    }

    /// Arguments passed to `/usr/bin/osascript`.
    public static func osascriptArguments(for mode: LidSleepMode) -> [String] {
        ["-e", appleScript(for: mode)]
    }
}
