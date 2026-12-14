/// Parses the output of `pmset -g`.
public enum PmsetOutput {
    /// The key printed by `pmset -g` when sleep has been disabled.
    public static let sleepDisabledKey = "SleepDisabled"

    /// Reads the `SleepDisabled` flag out of `pmset -g` output.
    ///
    /// - Returns: `true` when `SleepDisabled` is `1` (stay awake with the lid
    ///   closed), `false` when the line is missing or `0` (the macOS default).
    public static func isSleepDisabled(in output: String) -> Bool {
        for line in output.split(whereSeparator: \.isNewline) {
            let fields = line.split(whereSeparator: { $0 == " " || $0 == "\t" })
            guard fields.count >= 2, fields[0] == sleepDisabledKey else { continue }
            return fields[1] == "1"
        }
        return false
    }
}
