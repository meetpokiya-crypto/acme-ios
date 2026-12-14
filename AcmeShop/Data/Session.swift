import Foundation

/// Demo sign-in: one account, a lockout after too many wrong passwords, and "Keep me signed in".
enum Session {
    static let demoEmail = "demo@acme.test"
    static let demoPassword = "Passw0rd!"
    static let demoName = "Demo Shopper"
    static let maxAttempts = 5

    enum Result { case ok, wrong, locked }

    private static var failedAttempts = 0
    private(set) static var email: String?

    static func signIn(email: String, password: String, remember: Bool) -> Result {
        if failedAttempts >= maxAttempts { return .locked }
        guard email.trimmingCharacters(in: .whitespaces).lowercased() == demoEmail, password == demoPassword else {
            failedAttempts += 1
            return failedAttempts >= maxAttempts ? .locked : .wrong
        }
        failedAttempts = 0
        self.email = demoEmail
        UserDefaults.standard.set(remember, forKey: "acme.remember")
        UserDefaults.standard.set(demoEmail, forKey: "acme.email")
        return .ok
    }

    /// Signed in from an earlier run with "Keep me signed in".
    static func restore() -> Bool {
        guard UserDefaults.standard.bool(forKey: "acme.remember") else { return false }
        email = UserDefaults.standard.string(forKey: "acme.email")
        return email != nil
    }

    static func signOut() {
        email = nil
        UserDefaults.standard.removeObject(forKey: "acme.remember")
        UserDefaults.standard.removeObject(forKey: "acme.email")
    }

    static var firstName: String { String(demoName.split(separator: " ").first ?? "") }
}
