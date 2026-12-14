import Foundation

/// The shopping cart of this app run.
@Observable
final class Cart {
    /// At most this many of one product.
    static let quantityMax = 10

    struct Line: Identifiable {
        let product: Product
        var quantity: Int
        var id: Int { product.id }
    }

    private(set) var lines: [Line] = []
    private(set) var coupon: String?

    var itemCount: Int { lines.reduce(0) { $0 + $1.quantity } }
    var subtotal: Double { lines.reduce(0) { $0 + $1.product.price * Double($1.quantity) } }
    var totals: Pricing.Totals { Pricing.totals(subtotal: subtotal, coupon: coupon) }

    @discardableResult
    func add(_ product: Product) -> Bool {
        guard let i = lines.firstIndex(where: { $0.product.id == product.id }) else {
            lines.append(Line(product: product, quantity: 1))
            return true
        }
        guard lines[i].quantity < Cart.quantityMax else { return false }
        lines[i].quantity += 1
        return true
    }

    /// False when the line is already at quantityMax.
    func increase(_ productId: Int) -> Bool {
        guard let i = lines.firstIndex(where: { $0.product.id == productId }), lines[i].quantity < Cart.quantityMax else { return false }
        lines[i].quantity += 1
        return true
    }

    func decrease(_ productId: Int) {
        guard let i = lines.firstIndex(where: { $0.product.id == productId }) else { return }
        lines[i].quantity -= 1
        if lines[i].quantity <= 0 { lines.remove(at: i) }
    }

    func remove(_ productId: Int) {
        lines.removeAll { $0.product.id == productId }
    }

    /// True when the code is a known coupon.
    func applyCoupon(_ code: String) -> Bool {
        let c = code.trimmingCharacters(in: .whitespaces).uppercased()
        guard Pricing.coupons[c] != nil else { return false }
        coupon = c
        return true
    }

    func clear() {
        lines = []
        coupon = nil
    }
}
