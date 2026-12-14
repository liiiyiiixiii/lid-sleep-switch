/// The two power modes this app can switch between.
public enum LidSleepMode: String, Sendable, CaseIterable {
    /// Default macOS behaviour: closing the lid puts the Mac to sleep.
    case sleepOnLidClose

    /// Closing the lid keeps the Mac awake.
    /// Backed by `pmset -a disablesleep 1` (a.k.a. `SleepDisabled`).
    case stayAwakeWithLidClosed

    public init(sleepDisabled: Bool) {
        self = sleepDisabled ? .stayAwakeWithLidClosed : .sleepOnLidClose
    }

    /// `true` when the system-wide `SleepDisabled` flag is set.
    public var sleepDisabled: Bool {
        self == .stayAwakeWithLidClosed
    }

    /// Whether this is the macOS default behaviour (sleep on lid close).
    public var isDefault: Bool {
        self == .sleepOnLidClose
    }
}
