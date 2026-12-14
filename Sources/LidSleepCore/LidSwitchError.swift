/// Errors surfaced while reading or changing the lid-sleep setting.
public enum LidSwitchError: Error, Sendable, Equatable {
    /// A helper process could not be started.
    case processLaunchFailed(executable: String, message: String)

    /// `pmset -g` failed or produced unusable output.
    case stateUnreadable

    /// The user dismissed the system authorization dialog.
    case authorizationCancelled

    /// The privileged command ran but reported a failure.
    case commandFailed(exitCode: Int32, message: String)
}
