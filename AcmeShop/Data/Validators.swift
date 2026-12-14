import Foundation

/// Form checks. The messages are in Localizable.strings.
enum Validators {
    static func isEmail(_ value: String) -> Bool {
        value.trimmingCharacters(in: .whitespaces).range(of: #"^[^@\s]+@[^@\s]+\.[^@\s]+$"#, options: .regularExpression) != nil
    }

    /// A card number: 16 digits, spaces allowed.
    static func isCardNumber(_ value: String) -> Bool {
        let digits = value.replacingOccurrences(of: " ", with: "")
        return digits.count == 16 && digits.allSatisfy(\.isNumber)
    }

    /// Test card numbers the payment service always declines.
    static let declinedCards: Set<String> = ["4000000000000002"]

    static func digits(_ value: String) -> String {
        value.filter(\.isNumber)
    }
}
