import XCTest
@testable import AcmeShop

final class PricingTests: XCTestCase {
    func testTaxIsAddedToTheSubtotal() {
        let t = Pricing.totals(subtotal: 50, coupon: nil)
        XCTAssertEqual(t.tax, 4, accuracy: 0.001)
        XCTAssertEqual(t.total, 61.99, accuracy: 0.001) // 50 + 4 tax + 7.99 shipping
    }

    func testShippingIsFreeFromOneHundredDollars() {
        XCTAssertEqual(Pricing.totals(subtotal: 100, coupon: nil).shipping, 0, accuracy: 0.001)
        XCTAssertEqual(Pricing.totals(subtotal: 99.99, coupon: nil).shipping, Pricing.shippingFee, accuracy: 0.001)
    }

    func testSave10TakesTenPercentOff() {
        let t = Pricing.totals(subtotal: 80, coupon: "SAVE10")
        XCTAssertEqual(t.discount, 8, accuracy: 0.001)
        XCTAssertEqual(t.tax, 5.76, accuracy: 0.001) // 8% of 72
    }
}
