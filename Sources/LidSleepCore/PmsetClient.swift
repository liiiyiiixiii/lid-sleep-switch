import Foundation

/// Reads and changes the system-wide lid-sleep setting.
public struct PmsetClient: Sendable {
    private let runner: any CommandRunning

    public init(runner: any CommandRunning = SystemCommandRunner()) {
        self.runner = runner
    }

    /// Reads the current mode via `pmset -g`.
    public func readMode() -> Result<LidSleepMode, LidSwitchError> {
        do {
            let result = try runner.run(
                executablePath: LidSwitchCommand.pmsetPath,
                arguments: ["-g"]
            )
            guard result.exitCode == 0 else {
                return .failure(.stateUnreadable)
            }
            let sleepDisabled = PmsetOutput.isSleepDisabled(in: result.standardOutput)
            return .success(LidSleepMode(sleepDisabled: sleepDisabled))
        } catch {
            return .failure(.stateUnreadable)
        }
    }

    /// Changes the mode via the system authorization dialog.
    ///
    /// This call blocks until the sheet has been dismissed, so callers should
    /// run it off the main thread.
    public func apply(_ mode: LidSleepMode) -> Result<Void, LidSwitchError> {
        do {
            let result = try runner.run(
                executablePath: LidSwitchCommand.osascriptPath,
                arguments: LidSwitchCommand.osascriptArguments(for: mode)
            )
            guard result.exitCode == 0 else {
                let message = result.standardError.trimmingCharacters(in: .whitespacesAndNewlines)
                if Self.isCancellation(message) {
                    return .failure(.authorizationCancelled)
                }
                return .failure(
                    .commandFailed(exitCode: result.exitCode, message: message)
                )
            }
            return .success(())
        } catch let error as LidSwitchError {
            return .failure(error)
        } catch {
            return .failure(
                .processLaunchFailed(
                    executable: LidSwitchCommand.osascriptPath,
                    message: error.localizedDescription
                )
            )
        }
    }

    /// `osascript` reports a dismissed authorization sheet with error `-128`.
    static func isCancellation(_ message: String) -> Bool {
        let markers = ["-128", "User canceled", "User cancelled", "已取消", "取消"]
        return markers.contains { message.localizedCaseInsensitiveContains($0) }
    }
}
