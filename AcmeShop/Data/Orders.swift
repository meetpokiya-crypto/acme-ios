import Foundation

/// Orders placed in this app run, numbered ACME-1001, ACME-1002, ...
enum Orders {
    private static var next = 1001

    static func place() -> String {
        defer { next += 1 }
        return "ACME-\(next)"
    }
}
