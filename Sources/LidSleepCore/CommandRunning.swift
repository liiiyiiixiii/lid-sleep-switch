import Foundation

/// Result of running a short-lived helper process.
public struct CommandResult: Sendable, Equatable {
    public let exitCode: Int32
    public let standardOutput: String
    public let standardError: String

    public init(exitCode: Int32, standardOutput: String, standardError: String) {
        self.exitCode = exitCode
        self.standardOutput = standardOutput
        self.standardError = standardError
    }
}

/// Abstraction over process execution so the domain logic can be checked
/// on machines without touching the real power management state.
public protocol CommandRunning: Sendable {
    func run(executablePath: String, arguments: [String]) throws -> CommandResult
}

/// Runs helper processes with `Foundation.Process`.
public struct SystemCommandRunner: CommandRunning {
    public init() {}

    public func run(executablePath: String, arguments: [String]) throws -> CommandResult {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executablePath)
        process.arguments = arguments

        let standardOutput = Pipe()
        let standardError = Pipe()
        process.standardOutput = standardOutput
        process.standardError = standardError

        do {
            try process.run()
        } catch {
            throw LidSwitchError.processLaunchFailed(
                executable: executablePath,
                message: error.localizedDescription
            )
        }

        // Both helpers only emit a handful of bytes, so reading them
        // sequentially after the process exits cannot fill a pipe buffer.
        let outputData = standardOutput.fileHandleForReading.readDataToEndOfFile()
        let errorData = standardError.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()

        return CommandResult(
            exitCode: process.terminationStatus,
            standardOutput: String(decoding: outputData, as: UTF8.self),
            standardError: String(decoding: errorData, as: UTF8.self)
        )
    }
}
