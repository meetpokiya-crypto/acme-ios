import SwiftUI

struct OrderConfirmationView: View {
    @Environment(AppState.self) private var app
    let orderNumber: String

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(L("order.thanks"))
                .font(.title2.bold())
                .accessibilityIdentifier("confirmationTitle")
            Text(String(format: L("order.number"), orderNumber))
                .accessibilityIdentifier("orderNumber")
            Button(L("order.continue")) { app.path = [] }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("continueShoppingButton")
            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .navigationBarBackButtonHidden()
    }
}
