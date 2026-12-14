import Foundation
import LidSleepCore

/// Resolves user-visible strings from the app bundle's `Localizable.strings`.
enum L10n {
    static func string(_ key: L10nKey) -> String {
        NSLocalizedString(
            key.rawValue,
            tableName: nil,
            bundle: .main,
            value: key.english,
            comment: ""
        )
    }
}
