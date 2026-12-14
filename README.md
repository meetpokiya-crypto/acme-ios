# Acme Shop for iOS

A small shop app (sign in, products, cart, checkout, settings) for testing **Git Code Impact** on iOS. It needs no
server: the catalog is bundled in `AcmeShop/Resources/products.json`, in the same shape the Acme API returns.

* SwiftUI with `accessibilityIdentifier` on every element the test cases use; texts in `AcmeShop/en.lproj/Localizable.strings`.
* The checkout screen is UIKit (`CheckoutViewController`, `accessibilityIdentifier = "..."`).
* Unit tests: `AcmeShopTests` (`xcodebuild test`). iOS 17 or newer.

## Build

Open `AcmeShop.xcodeproj` in Xcode 16 or newer.

* **Simulator**: `xcodebuild -project AcmeShop.xcodeproj -scheme AcmeShop -destination 'platform=iOS Simulator,name=iPhone 17' build`
* **Real device (.ipa for TestGrid)**: set your Team under Signing & Capabilities (bundle id `com.acme.ShopApp`, change it if
  your team needs another), then Product → Archive → Distribute App → Development (or Ad Hoc) → export the .ipa.

Upload the .ipa to the TestGrid project version (iOS). Demo account: `demo@acme.test` / `Passw0rd!`.

## Test with Git Code Impact

1. Push this repository to GitHub and connect it in the workflow's **Git Configure** agent (same steps as acme-workspace).
2. Create the test cases in [docs/TEST_CASES.md](docs/TEST_CASES.md) in the workflow's project version.
3. Push one scenario from [docs/CODE_CHANGE_SCENARIOS.md](docs/CODE_CHANGE_SCENARIOS.md) and compare the report with its answer key.
4. To confirm by a run: build the .ipa from the pushed commit, upload it, and use **Run affected test cases** with that build.
