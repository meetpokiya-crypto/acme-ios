import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var app

    var body: some View {
        @Bindable var app = app
        Form {
            Text(String(format: L("settings.signedInAs"), Session.email ?? Session.demoEmail))
                .accessibilityIdentifier("signedInAs")
            Toggle(L("settings.darkMode"), isOn: $app.darkMode)
                .accessibilityIdentifier("darkModeToggle")
            Button(L("settings.signOut"), role: .destructive) { app.signOut() }
                .accessibilityIdentifier("signOutButton")
        }
        .navigationTitle(L("settings.title"))
    }
}
