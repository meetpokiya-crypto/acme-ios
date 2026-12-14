import SwiftUI

struct CartView: View {
    @Environment(AppState.self) private var app
    @State private var couponCode = ""
    @State private var couponMessage: String?
    @State private var couponOK = false
    @State private var quantityError: String?

    var body: some View {
        let cart = app.cart
        let t = cart.totals
        List {
            if cart.lines.isEmpty {
                Text(L("cart.empty"))
                    .accessibilityIdentifier("emptyCartText")
            } else {
                Section {
                    ForEach(cart.lines) { line in
                        HStack {
                            Text(line.product.name)
                                .accessibilityIdentifier("cartItemName_\(line.id)")
                            Spacer()
                            Button {
                                cart.decrease(line.id)
                                quantityError = nil
                            } label: {
                                Image(systemName: "minus.circle")
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel(L("cart.decrease"))
                            .accessibilityIdentifier("decreaseQty_\(line.id)")

                            Text("\(line.quantity)")
                                .frame(minWidth: 24)
                                .accessibilityIdentifier("cartItemQty_\(line.id)")

                            Button {
                                if !cart.increase(line.id) {
                                    quantityError = String(format: L("cart.qtyLimit"), Cart.quantityMax)
                                }
                            } label: {
                                Image(systemName: "plus.circle")
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel(L("cart.increase"))
                            .accessibilityIdentifier("increaseQty_\(line.id)")

                            Button(L("cart.remove")) { cart.remove(line.id) }
                                .buttonStyle(.borderless)
                                .accessibilityIdentifier("removeItem_\(line.id)")
                        }
                    }
                    if let quantityError {
                        Text(quantityError)
                            .foregroundStyle(.red)
                            .accessibilityIdentifier("qtyError")
                    }
                }

                Section {
                    HStack {
                        TextField(L("cart.coupon"), text: $couponCode)
                            .textInputAutocapitalization(.characters)
                            .accessibilityIdentifier("couponField")
                        Button(L("cart.apply")) {
                            couponOK = cart.applyCoupon(couponCode)
                            couponMessage = couponOK
                                ? String(format: L("cart.couponApplied"), couponCode.trimmingCharacters(in: .whitespaces).uppercased())
                                : L("cart.couponInvalid")
                        }
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("applyCouponButton")
                    }
                    if let couponMessage {
                        Text(couponMessage)
                            .foregroundStyle(couponOK ? .green : .red)
                            .accessibilityIdentifier("couponMessage")
                    }
                }

                Section {
                    Text(L("cart.subtotal") + ": " + Pricing.money(t.subtotal)).accessibilityIdentifier("subtotalValue")
                    if t.discount > 0 {
                        Text(L("cart.discount") + ": -" + Pricing.money(t.discount)).accessibilityIdentifier("discountValue")
                    }
                    Text(L("cart.tax") + ": " + Pricing.money(t.tax)).accessibilityIdentifier("taxValue")
                    Text(L("cart.shipping") + ": " + (t.shipping == 0 ? L("cart.shippingFree") : Pricing.money(t.shipping)))
                        .accessibilityIdentifier("shippingValue")
                    Text(L("cart.total") + ": " + Pricing.money(t.total))
                        .bold()
                        .accessibilityIdentifier("totalValue")
                }

                Button(L("cart.checkout")) { app.path.append(.checkout) }
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("checkoutButton")
            }
        }
        .navigationTitle(L("cart.title"))
    }
}
