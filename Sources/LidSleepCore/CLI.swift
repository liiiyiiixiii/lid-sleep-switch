/// What the command line arguments ask the executable to do.
public enum CLIAction: Equatable, Sendable {
    case openApp
    case printState
    case printVersion
    case printHelp
    case unknownOption(String)
}

/// Minimal command line parsing shared by the app and the checks runner.
public enum CLI {
    public static let usage = """
        Lid Sleep Switch — toggle lid-close sleep on macOS.

        USAGE:
          LidSleepSwitch                 Open the switch panel (default)
          LidSleepSwitch --print-state   Print the current mode and exit
          LidSleepSwitch --version       Print the version and exit
          LidSleepSwitch --help          Show this help and exit

        OPTIONS:
          --print-state   Print "enabled" when the Mac sleeps on lid close
                          (the macOS default), or "disabled" when it stays
                          awake with the lid closed.
          --version       Print the bundled version ("dev" outside an app bundle).
          -h, --help      Show this help.

        Changing the setting always requires administrator authorization
        (Touch ID or your login password).
        """

    /// Parses arguments that *exclude* the executable path.
    public static func parse(arguments: [String]) -> CLIAction {
        var action: CLIAction = .openApp
        for argument in arguments {
            switch argument {
            case "--print-state":
                action = .printState
            case "--version":
                action = .printVersion
            case "-h", "--help":
                action = .printHelp
            case let unknown where unknown.hasPrefix("-"):
                return .unknownOption(unknown)
            default:
                continue
            }
        }
        return action
    }
}
