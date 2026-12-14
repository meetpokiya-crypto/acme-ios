import SwiftUI
import UIKit

/// The checkout form, built with UIKit (the rest of the app is SwiftUI).
final class CheckoutViewController: UIViewController {
    var total: Double = 0
    var onPlaced: ((String) -> Void)?

    private let fullNameField = UITextField()
    private let addressField = UITextField()
    private let cardNumberField = UITextField()
    private let totalLabel = UILabel()
    private let errorLabel = UILabel()
    private let placeOrderButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        fullNameField.placeholder = L("checkout.fullName")
        fullNameField.accessibilityIdentifier = "fullNameField"
        addressField.placeholder = L("checkout.address")
        addressField.accessibilityIdentifier = "addressField"
        cardNumberField.placeholder = L("checkout.cardNumber")
        cardNumberField.keyboardType = .numberPad
        cardNumberField.accessibilityIdentifier = "cardNumberField"
        for field in [fullNameField, addressField, cardNumberField] {
            field.borderStyle = .roundedRect
        }

        totalLabel.text = L("cart.total") + ": " + Pricing.money(total)
        totalLabel.font = .boldSystemFont(ofSize: 17)
        totalLabel.accessibilityIdentifier = "orderTotal"

        errorLabel.textColor = .systemRed
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true
        errorLabel.accessibilityIdentifier = "checkoutError"

        var config = UIButton.Configuration.filled()
        config.title = L("checkout.placeOrder")
        placeOrderButton.configuration = config
        placeOrderButton.accessibilityIdentifier = "placeOrderButton"
        placeOrderButton.addTarget(self, action: #selector(placeOrder), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [fullNameField, addressField, cardNumberField, totalLabel, errorLabel, placeOrderButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])
    }

    @objc private func placeOrder() {
        let card = Validators.digits(cardNumberField.text ?? "")
        let error: String?
        if (fullNameField.text ?? "").trimmingCharacters(in: .whitespaces).isEmpty {
            error = L("error.nameRequired")
        } else if (addressField.text ?? "").trimmingCharacters(in: .whitespaces).isEmpty {
            error = L("error.addressRequired")
        } else if !Validators.isCardNumber(card) {
            error = L("error.cardInvalid")
        } else if Validators.declinedCards.contains(card) {
            error = L("error.cardDeclined")
        } else {
            error = nil
        }
        if let error {
            errorLabel.text = error
            errorLabel.isHidden = false
            return
        }
        onPlaced?(Orders.place())
    }
}

struct CheckoutView: UIViewControllerRepresentable {
    @Environment(AppState.self) private var app

    func makeUIViewController(context: Context) -> CheckoutViewController {
        let vc = CheckoutViewController()
        vc.total = app.cart.totals.total
        vc.onPlaced = { order in
            app.cart.clear()
            app.path = [.confirmation(order)]
        }
        return vc
    }

    func updateUIViewController(_ vc: CheckoutViewController, context: Context) {}
}
