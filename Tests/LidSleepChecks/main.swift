import Foundation
import LidSleepCore

// MARK: - Tiny check harness

/// Dependency-free check runner used instead of XCTest so the project can be
/// verified with the Command Line Tools only (no full Xcode required).
final class CheckRunner {
    private var executed = 0
    private var failures = 0

    func section(_ title: String) {
        print("\n\(title)")
    }

    func expect(
        _ condition: Bool,
        _ description: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        executed += 1
        if condition {
            print("  ok    \(description)")
        } else {
            failures += 1
            print("  FAIL  \(description)  (\(file):\(line))")
        }
    }

    func expectEqual<T: Equatable>(
        _ actual: T,
        _ expected: T,
        _ description: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        executed += 1
        if actual == expected {
            print("  ok    \(description)")
        } else {
            failures += 1
            print("  FAIL  \(description) — got \(actual), expected \(expected)  (\(file):\(line))")
        }
    }

    func expectSuccess(
        _ result: Result<Void, LidSwitchError>,
        _ description: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        switch result {
        case .success:
            expect(true, description, file: file, line: line)
        case .failure(let error):
            expect(false, "\(description) (got failure: \(error))", file: file, line: line)
        }
    }

    func expectFailure(
        _ result: Result<Void, LidSwitchError>,
        _ expected: LidSwitchError,
        _ description: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        switch result {
        case .success:
            expect(false, "\(description) (expected failure, got success)", file: file, line: line)
        case .failure(let error):
            expect(
                error == expected,
                "\(description) (got: \(error), expected: \(expected))",
                file: file,
                line: line
            )
        }
    }

    func finish() -> Never {
        print(String(repeating: "-", count: 60))
        print("\(executed) checks, \(failures) failure(s)")
        exit(failures == 0 ? EXIT_SUCCESS : EXIT_FAILURE)
    }
}

// MARK: - Stubs

struct StubRunner: CommandRunning {
    let outcome: Result<CommandResult, LidSwitchError>

    func run(executablePath: String, arguments: [String]) throws -> CommandResult {
        switch outcome {
        case .success(let result):
            return result
        case .failure(let error):
            throw error
        }
    }
}

// MARK: - Paths

let repositoryRoot: URL = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()  // main.swift
    .deletingLastPathComponent()  // LidSleepChecks
    .deletingLastPathComponent()  // Tests -> repository root

// MARK: - Helpers

func parseStringsFile(at url: URL) -> (values: [String: String], duplicates: [String])? {
    guard let content = try? String(contentsOf: url, encoding: .utf8) else { return nil }

    var values: [String: String] = [:]
    var duplicates: [String] = []
    var inBlockComment = false

    let pattern = #"^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$"#
    let regex = try! NSRegularExpression(pattern: pattern)

    for rawLine in content.split(whereSeparator: \.isNewline) {
        var line = String(rawLine).trimmingCharacters(in: .whitespaces)

        if inBlockComment {
            if let end = line.range(of: "*/") {
                line = String(line[end.upperBound...]).trimmingCharacters(in: .whitespaces)
                inBlockComment = false
            } else {
                continue
            }
        }
        if line.hasPrefix("//") || line.isEmpty { continue }
        if line.hasPrefix("/*") {
            if let end = line.range(of: "*/") {
                line = String(line[end.upperBound...]).trimmingCharacters(in: .whitespaces)
                if line.isEmpty { continue }
            } else {
                inBlockComment = true
                continue
            }
        }

        let range = NSRange(line.startIndex..., in: line)
        guard let match = regex.firstMatch(in: line, range: range) else { continue }
        guard
            let keyRange = Range(match.range(at: 1), in: line),
            let valueRange = Range(match.range(at: 2), in: line)
        else { continue }

        let key = String(line[keyRange])
        let value = String(line[valueRange])
        if values[key] != nil { duplicates.append(key) }
        values[key] = value
    }

    return (values, duplicates)
}

func loadStrings(localization: String) -> [String: String]? {
    let url =
        repositoryRoot
        .appendingPathComponent(
            "Sources/LidSleepSwitch/Resources/\(localization).lproj/Localizable.strings")
    return parseStringsFile(at: url)?.values
}

// MARK: - Checks

let runner = CheckRunner()
print("Lid Sleep Switch checks")
print("Repository: \(repositoryRoot.path)")

// MARK: pmset output parsing

runner.section("PmsetOutput.isSleepDisabled")

let parseCases: [(name: String, output: String, expected: Bool)] = [
    ("explicit 1 disables sleep", "SleepDisabled 1", true),
    ("explicit 0 keeps the default", "SleepDisabled 0", false),
    ("tab separated", "SleepDisabled\t1", true),
    ("leading and repeated spaces", "  SleepDisabled    1  ", true),
    ("missing key means default", "Currently in use:\n sleep 1", false),
    ("key without value means default", "SleepDisabled", false),
    ("key must be the first field", "Foo SleepDisabled 1", false),
    ("only the value 1 disables sleep", "SleepDisabled 2", false),
    (
        "realistic pmset -g output",
        """
        System-wide power settings:
         SleepDisabled		1
        Currently in use:
         standby              1
         sleep                1
        """,
        true
    ),
]
for testCase in parseCases {
    runner.expectEqual(
        PmsetOutput.isSleepDisabled(in: testCase.output),
        testCase.expected,
        testCase.name
    )
}

// MARK: mode mapping

runner.section("LidSleepMode")

runner.expectEqual(LidSleepMode(sleepDisabled: true), .stayAwakeWithLidClosed, "true -> awake")
runner.expectEqual(LidSleepMode(sleepDisabled: false), .sleepOnLidClose, "false -> default")
runner.expect(LidSleepMode.stayAwakeWithLidClosed.sleepDisabled, "awake disables sleep")
runner.expect(!LidSleepMode.sleepOnLidClose.sleepDisabled, "default keeps sleep enabled")
runner.expect(LidSleepMode.sleepOnLidClose.isDefault, "sleep on lid close is the default")
runner.expect(!LidSleepMode.stayAwakeWithLidClosed.isDefault, "awake is not the default")
runner.expectEqual(LidSleepMode.allCases.count, 2, "exactly two modes")

// MARK: command building

runner.section("LidSwitchCommand")

runner.expectEqual(
    LidSwitchCommand.pmsetArguments(for: .sleepOnLidClose),
    ["-a", "disablesleep", "0"],
    "default mode clears the flag"
)
runner.expectEqual(
    LidSwitchCommand.pmsetArguments(for: .stayAwakeWithLidClosed),
    ["-a", "disablesleep", "1"],
    "awake mode sets the flag"
)
runner.expectEqual(
    LidSwitchCommand.shellInvocation(for: .stayAwakeWithLidClosed),
    "/usr/bin/pmset -a disablesleep 1",
    "shell invocation uses the absolute pmset path"
)
runner.expectEqual(
    LidSwitchCommand.appleScript(for: .stayAwakeWithLidClosed),
    #"do shell script "/usr/bin/pmset -a disablesleep 1" with administrator privileges"#,
    "AppleScript asks for administrator privileges"
)
runner.expectEqual(
    LidSwitchCommand.osascriptArguments(for: .sleepOnLidClose),
    ["-e", LidSwitchCommand.appleScript(for: .sleepOnLidClose)],
    "osascript receives the script through -e"
)
runner.expect(
    FileManager.default.isExecutableFile(atPath: LidSwitchCommand.pmsetPath),
    "\(LidSwitchCommand.pmsetPath) exists"
)
runner.expect(
    FileManager.default.isExecutableFile(atPath: LidSwitchCommand.osascriptPath),
    "\(LidSwitchCommand.osascriptPath) exists"
)

// MARK: client behavior

runner.section("PmsetClient")

func client(_ outcome: Result<CommandResult, LidSwitchError>) -> PmsetClient {
    PmsetClient(runner: StubRunner(outcome: outcome))
}

let awakeOutput = CommandResult(
    exitCode: 0, standardOutput: " System-wide power settings:\n SleepDisabled\t1\n",
    standardError: "")
runner.expectEqual(
    client(.success(awakeOutput)).readMode(),
    .success(.stayAwakeWithLidClosed),
    "reads the awake mode"
)

let defaultOutput = CommandResult(
    exitCode: 0, standardOutput: " System-wide power settings:\n SleepDisabled\t0\n",
    standardError: "")
runner.expectEqual(
    client(.success(defaultOutput)).readMode(),
    .success(.sleepOnLidClose),
    "reads the default mode"
)

let unreadable = CommandResult(exitCode: 1, standardOutput: "", standardError: "boom")
runner.expectEqual(
    client(.success(unreadable)).readMode(),
    .failure(.stateUnreadable),
    "non-zero pmset exit code is unreadable"
)
runner.expectEqual(
    client(.failure(.processLaunchFailed(executable: "x", message: "y"))).readMode(),
    .failure(.stateUnreadable),
    "process launch failures are unreadable"
)

let success = CommandResult(exitCode: 0, standardOutput: "", standardError: "")
runner.expectSuccess(
    client(.success(success)).apply(.sleepOnLidClose),
    "successful switch"
)

let cancelled = CommandResult(
    exitCode: 1,
    standardOutput: "",
    standardError: "execution error: User canceled. (-128)"
)
runner.expectFailure(
    client(.success(cancelled)).apply(.stayAwakeWithLidClosed),
    .authorizationCancelled,
    "dismissed authorization sheet maps to cancellation"
)

let failed = CommandResult(
    exitCode: 1, standardOutput: "", standardError: "execution error: something broke (-1700)")
runner.expectFailure(
    client(.success(failed)).apply(.stayAwakeWithLidClosed),
    .commandFailed(exitCode: 1, message: "execution error: something broke (-1700)"),
    "other errors become commandFailed"
)

runner.expectFailure(
    client(.failure(.processLaunchFailed(executable: "/usr/bin/osascript", message: "denied")))
        .apply(.stayAwakeWithLidClosed),
    .processLaunchFailed(executable: "/usr/bin/osascript", message: "denied"),
    "process launch failures are reported"
)

// MARK: CLI parsing

runner.section("CLI.parse")

runner.expectEqual(CLI.parse(arguments: []), .openApp, "no arguments opens the app")
runner.expectEqual(CLI.parse(arguments: ["--print-state"]), .printState, "--print-state")
runner.expectEqual(CLI.parse(arguments: ["--version"]), .printVersion, "--version")
runner.expectEqual(CLI.parse(arguments: ["--help"]), .printHelp, "--help")
runner.expectEqual(CLI.parse(arguments: ["-h"]), .printHelp, "-h")
runner.expectEqual(
    CLI.parse(arguments: ["--nope"]),
    .unknownOption("--nope"),
    "unknown flags are rejected"
)
runner.expectEqual(
    CLI.parse(arguments: ["--print-state", "--nope"]),
    .unknownOption("--nope"),
    "unknown flags win over known ones"
)
for flag in ["--print-state", "--version", "--help"] {
    runner.expect(CLI.usage.contains(flag), "usage documents \(flag)")
}

// MARK: repository metadata

runner.section("Repository metadata")

let versionURL = repositoryRoot.appendingPathComponent("VERSION")
let version =
    (try? String(contentsOf: versionURL, encoding: .utf8))?
    .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
let semverPattern = #"^\d+\.\d+\.\d+$"#
runner.expect(
    version.range(of: semverPattern, options: .regularExpression) != nil,
    "VERSION is a semantic version (got: \(version))"
)

let plistURL = repositoryRoot.appendingPathComponent("packaging/Info.plist.template")
let plistTemplate = try? String(contentsOf: plistURL, encoding: .utf8)
runner.expect(
    plistTemplate?.contains("__VERSION__") == true, "Info.plist has a version placeholder")
runner.expect(
    plistTemplate?.contains("__BUILD_NUMBER__") == true, "Info.plist has a build number placeholder"
)
runner.expect(
    plistTemplate?.contains("io.github.liiiiyiiixiii.lidsleepswitch") == true,
    "Info.plist has the bundle identifier"
)

for asset in ["Assets/AppIcon.icns", "LICENSE", "README.md", "README.zh-CN.md"] {
    let url = repositoryRoot.appendingPathComponent(asset)
    runner.expect(FileManager.default.fileExists(atPath: url.path), "\(asset) exists")
}

// MARK: localization

runner.section("Localization")

let allKeys = Set(L10nKey.allCases.map(\.rawValue))
for localization in ["en", "zh-Hans"] {
    guard let values = loadStrings(localization: localization) else {
        runner.expect(false, "\(localization).lproj/Localizable.strings is readable")
        continue
    }
    let parsed = parseStringsFile(
        at: repositoryRoot.appendingPathComponent(
            "Sources/LidSleepSwitch/Resources/\(localization).lproj/Localizable.strings")
    )
    runner.expect(parsed?.duplicates.isEmpty == true, "\(localization): no duplicate keys")

    let keys = Set(values.keys)
    let missing = allKeys.subtracting(keys).sorted()
    let unknown = keys.subtracting(allKeys).sorted()
    runner.expect(missing.isEmpty, "\(localization): no missing keys (missing: \(missing))")
    runner.expect(unknown.isEmpty, "\(localization): no unknown keys (unknown: \(unknown))")

    let emptyValues = values.filter { $0.value.isEmpty }.map(\.key).sorted()
    runner.expect(emptyValues.isEmpty, "\(localization): no empty values")

    let plistStringsURL = repositoryRoot.appendingPathComponent(
        "Sources/LidSleepSwitch/Resources/\(localization).lproj/InfoPlist.strings")
    let infoPlist = parseStringsFile(at: plistStringsURL)?.values ?? [:]
    runner.expect(
        infoPlist["CFBundleDisplayName"]?.isEmpty == false,
        "\(localization): CFBundleDisplayName is present"
    )
}

let english = loadStrings(localization: "en") ?? [:]
let chinese = loadStrings(localization: "zh-Hans") ?? [:]
let untranslated = L10nKey.allCases
    .filter { chinese[$0.rawValue] == english[$0.rawValue] }
    .map(\.rawValue)
runner.expect(untranslated.isEmpty, "zh-Hans translates every key (untranslated: \(untranslated))")

runner.finish()
