import Foundation

/// Prices, coupons, tax and shipping: the same rules as the Acme web shop.
enum Pricing {
    static let taxRate = 0.08
    static let freeShippingThreshold = 100.0
    static let shippingFee = 7.99

    /// Coupon code to percent off.
    static let coupons: [String: Int] = [
        "SAVE10": 10,
        "WELCOME5": 5,
    ]

    struct Totals {
        let subtotal: Double
        let discount: Double
        let tax: Double
        let shipping: Double
        let total: Double
    }

    static func totals(subtotal: Double, coupon: String?) -> Totals {
        let percent = coupon.flatMap { coupons[$0] } ?? 0
        let discount = round(subtotal * Double(percent) / 100)
        let taxed = subtotal - discount
        let tax = round(taxed * taxRate)
        let shipping = (subtotal == 0 || subtotal >= freeShippingThreshold) ? 0 : shippingFee
        return Totals(subtotal: subtotal, discount: discount, tax: tax, shipping: shipping, total: round(taxed + tax + shipping))
    }

    static func money(_ value: Double) -> String {
        String(format: "$%.2f", value)
    }

    private static func round(_ v: Double) -> Double {
        (v * 100).rounded() / 100
    }
}
