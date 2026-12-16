import SwiftUI

@main
struct AcmeShopApp: App {
    @State private var app = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(app)
                .preferredColorScheme(app.darkMode ? .dark : .light)
        }
    }
}

/// A localized text from Localizable.strings.
func L(_ key: String) -> String {
    NSLocalizedString(key, comment: "")
}

/// Screens pushed on the navigation stack after sign-in.
enum Route: Hashable {
    case cart
    case checkout
    case confirmation(String)
    case settings
}

@Observable
final class AppState {
    // "Keep me signed in" is gone: every launch starts on the sign-in screen.
    var signedIn: Bool = false
    var path: [Route] = []
    var darkMode = false
    let cart = Cart()

    func signOut() {
        Session.signOut()
        cart.clear()
        path = []
        signedIn = false
    }
}

struct RootView: View {
    @Environment(AppState.self) private var app

    var body: some View {
        @Bindable var app = app
        if app.signedIn {
            NavigationStack(path: $app.path) {
                ProductsView()
                    .navigationDestination(for: Route.self) { route in
                        switch route {
                        case .cart: CartView()
                        case .checkout: CheckoutView().navigationTitle(L("checkout.title"))
                        case .confirmation(let order): OrderConfirmationView(orderNumber: order)
                        case .settings: SettingsView()
                        }
                    }
            }
        } else {
            LoginView()
        }
    }
}
