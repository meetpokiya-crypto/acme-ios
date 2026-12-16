import SwiftUI

struct LoginView: View {
    @Environment(AppState.self) private var app
    @State private var email = ""
    @State private var password = ""
    @State private var remember = false
    @State private var error: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(L("login.title"))
                    .font(.title2.bold())
                    .padding(.top, 48)
                    .accessibilityIdentifier("loginTitle")

                TextField(L("login.email"), text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("emailField")

                SecureField(L("login.password"), text: $password)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("passwordField")

                Toggle(L("login.remember"), isOn: $remember)
                    .accessibilityIdentifier("rememberToggle")

                if let error {
                    Text(error)
                        .foregroundStyle(.red)
                        .accessibilityIdentifier("loginError")
                }

                Button(L("login.signIn"), action: signIn)
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("signInButton")

                Text(L("login.demo"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("demoHint")
            }
            .padding(20)
        }
    }

    private func signIn() {
        if email.trimmingCharacters(in: .whitespaces).isEmpty {
            error = L("error.emailRequired")
        } else if !Validators.isEmail(email) {
            error = L("error.emailInvalid")
        } else if password.isEmpty {
            error = L("error.passwordRequired")
        } else {
            switch Session.signIn(email: email, password: password, remember: remember) {
            case .ok:
                error = nil
                // Cleared before the screen goes: with a password still in the field iOS offers to save it, and
                // that system prompt would cover the products screen during a test run.
                password = ""
                app.signedIn = true
            case .wrong:
                error = L("error.wrongCredentials")
            case .locked:
                error = L("error.locked")
            }
        }
    }
}
