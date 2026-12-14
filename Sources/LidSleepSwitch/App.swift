import AppKit
import LidSleepCore

/// Entry point: handles the command line flags, otherwise shows the panel.
@main
enum LidSleepSwitchApp {
    @MainActor
    static func main() {
        let action = CLI.parse(arguments: Array(CommandLine.arguments.dropFirst()))
        switch action {
        case .printHelp:
            print(CLI.usage)
            exit(EXIT_SUCCESS)
        case .printVersion:
            print(AppInfo.version)
            exit(EXIT_SUCCESS)
        case .printState:
            printCurrentStateAndExit()
        case .unknownOption(let option):
            let message = "Unknown option: \(option)\n\n\(CLI.usage)\n"
            FileHandle.standardError.write(Data(message.utf8))
            exit(EXIT_FAILURE)
        case .openApp:
            runApplication()
        }
    }

    @MainActor
    private static func printCurrentStateAndExit() -> Never {
        switch PmsetClient().readMode() {
        case .success(let mode):
            print(mode.isDefault ? "enabled" : "disabled")
            exit(EXIT_SUCCESS)
        case .failure:
            let message = "Failed to read power settings with `pmset -g`.\n"
            FileHandle.standardError.write(Data(message.utf8))
            exit(EXIT_FAILURE)
        }
    }

    @MainActor
    private static func runApplication() {
        let application = NSApplication.shared
        application.setActivationPolicy(.regular)

        let delegate = AppDelegate()
        // `NSApplication.delegate` is a weak reference, so keep it alive here.
        Self.applicationDelegate = delegate
        application.delegate = delegate

        application.run()
    }

    @MainActor private static var applicationDelegate: AppDelegate?
}
