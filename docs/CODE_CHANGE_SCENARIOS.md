# Code-change scenarios for Git Code Impact (iOS)

28 ready-made code changes to push to this repository, each with its answer key:

* **Fails**: the test cases that should be reported as failing, and the first failing step. Any test case not named passes.
* **Auto-heal**: how the result changes when auto-heal is on (the project setting or the workflow's Self-Healing agent).
  The answer keys assume auto-heal **off** unless this line says otherwise.
* **Passes**: test cases that use something on a changed line but still work, to check the review does not raise false alarms.
* **EXT-01** tests another app: it must never be reported as failing.

## How to run a scenario

```bash
node scripts/code-change-scenarios.mjs list
node scripts/code-change-scenarios.mjs show IO-01
node scripts/code-change-scenarios.mjs apply IO-01   # changes the files, does not commit
git diff
# commit and push with the commands it prints
```

After the review, put `main` back with `git revert --no-edit HEAD` and push (the revert should report no failing test case).
One scenario per push. `node scripts/code-change-scenarios.mjs check` confirms every scenario still applies.

**To confirm a prediction by running the test cases**, build the app from the pushed commit, upload the build to the
project version, then use **Run affected test cases** in the push's report and pick that build.

Some scenarios that change a business rule also break the repository's own unit tests (`xcodebuild test`), as a real change would.

## Scenarios

| Id | Group | Change | Fails (first failing step) |
|---|---|---|---|
| IO-01 | Locator | Rename the Sign in button accessibility id (signInButton → loginButton) | AUTH-01, AUTH-02, AUTH-03, AUTH-04: Tap Sign in button; PROD-01, PROD-02, PROD-03, CART-01, CART-02, CART-03, CART-04, CART-05, CHK-01, CHK-02, SET-01, SET-02: step 1.3 of the Sign in function (Tap Sign in button) |
| IO-02 | Locator | Rename the search field accessibility id (searchField → productSearchField) | PROD-01, PROD-03, CART-02, CART-03, CART-04, CART-05: Type into the search field |
| IO-03 | Locator | Rename the order number accessibility id (orderNumber → orderNumberText) | CHK-01: Check order number |
| IO-04 | Locator | Rename the Apply coupon accessibility id (applyCouponButton → redeemCouponButton) | none |
| IO-05 | Text | Relabel the Sign in button "Log in" (id unchanged) | none |
| IO-06 | Text | Change the sign-in title (Sign in to Acme → Welcome to Acme) | SET-01: Check login title "Sign in to Acme" |
| IO-07 | Text | Change the greeting (Welcome back → Hi) | AUTH-01: Check welcome text "Welcome back, Demo"; AUTH-04: Check welcome text contains "Welcome back" |
| IO-08 | Text | Change the wrong-password message | AUTH-02: Check login error "Wrong email or password." |
| IO-09 | Text | Relabel the coupon button (Apply → Redeem) | CART-03: Tap Apply button (xpath by label 'Apply') |
| IO-10 | Text | Change the empty-cart text (no test case checks it) | none |
| IO-11 | Logic | Raise the tax rate from 8% to 10% | CART-02: Check tax "Tax: $0.96" (now $1.20); CART-03: Check total "Total: $144.83" (now $147.51) |
| IO-12 | Logic | Raise the free-shipping threshold from $100 to $150 | CART-04: Check shipping "Shipping: Free" (now $7.99); CART-03: Check total "Total: $144.83" (now $152.82) |
| IO-13 | Logic | Replace coupon SAVE10 with SAVE15 | CART-03: Check coupon message "Coupon SAVE10 applied." |
| IO-14 | Logic | Lower the per-product quantity limit from 10 to 5 | CART-05: Check quantity "10" (it stops at 5) |
| IO-15 | Logic | Lock sign-in after 3 wrong passwords instead of 5 | none |
| IO-16 | Logic | Remove the declined-card check (UIKit screen) | CHK-02: Check checkout error "Your card was declined..." (the order goes through) |
| IO-17 | Visibility | Remove the "Keep me signed in" switch | AUTH-04: Tap Keep me signed in switch |
| IO-18 | Widget | Make the coupon Apply button a tappable Text (XCUIElementTypeButton → StaticText) | CART-03: Tap Apply button (xpath //XCUIElementTypeButton[@label='Apply'] no longer matches) |
| IO-19 | Navigation | Remove Settings from the products toolbar | SET-01, SET-02: Tap Settings (toolbar) |
| IO-20 | Timing | The product list takes 20 seconds to load | PROD-01, PROD-02, PROD-03, CART-01, CART-02, CART-03, CART-04, CART-05, CHK-01, CHK-02: the first step that needs the product list (a product name, or Add to cart), when its wait is shorter than 20 s |
| IO-21 | API contract | The catalog data renames its top-level key (products → items) | PROD-01, PROD-02, PROD-03, CART-01, CART-02, CART-03, CART-04, CART-05, CHK-01, CHK-02: the first step that needs a product: the list is empty ("No products match your search.") because products.json no longer decodes |
| IO-22 | No impact | Unit tests only | none |
| IO-23 | No impact | Documentation only | none |
| IO-24 | No impact | Comments only in application code | none |
| IO-25 | No impact | Rename a Localizable.strings key only (login.title → login.heading, same text) | none |
| IO-26 | No impact | Tint the Sign in button purple | none |
| IO-27 | Locator | UIKit: rename the Place order accessibility id (placeOrderButton → submitOrderButton) | CHK-01, CHK-02: Tap Place order |
| IO-28 | Mixed push | Three commits in one push: the wrong-password message, a comment, and docs | AUTH-02: Check login error "Wrong email or password." |

## Answer keys

### IO-01: Rename the Sign in button accessibility id (signInButton → loginButton)

**Fails**
* AUTH-01, AUTH-02, AUTH-03, AUTH-04: Tap Sign in button
* PROD-01, PROD-02, PROD-03, CART-01, CART-02, CART-03, CART-04, CART-05, CHK-01, CHK-02, SET-01, SET-02: step 1.3 of the Sign in function (Tap Sign in button)

**Auto-heal**: Auto-heal on: healed by the fallback xpath `//XCUIElementTypeButton[@label='Sign in']`, so all pass.

### IO-02: Rename the search field accessibility id (searchField → productSearchField)

**Fails**
* PROD-01, PROD-03, CART-02, CART-03, CART-04, CART-05: Type into the search field

**Auto-heal**: Auto-heal on: PROD-01 and PROD-03 are healed by their fallback xpath (placeholder "Search products"); CART-02 to CART-05 still fail.

### IO-03: Rename the order number accessibility id (orderNumber → orderNumberText)

**Fails**
* CHK-01: Check order number

**Auto-heal**: No fallback locator: fails with auto-heal on too.

### IO-04: Rename the Apply coupon accessibility id (applyCouponButton → redeemCouponButton)

**Fails**: none.

**Passes**: CART-03 finds Apply by its xpath (label "Apply"), not by the id: passes.

### IO-05: Relabel the Sign in button "Log in" (id unchanged)

**Fails**: none.

**Passes**: Every test case finds the button by its accessibility id: all pass.

### IO-06: Change the sign-in title (Sign in to Acme → Welcome to Acme)

**Fails**
* SET-01: Check login title "Sign in to Acme"

### IO-07: Change the greeting (Welcome back → Hi)

**Fails**
* AUTH-01: Check welcome text "Welcome back, Demo"
* AUTH-04: Check welcome text contains "Welcome back"

**Passes**: The Sign in function only waits for the welcome text to be visible: the other test cases pass.

### IO-08: Change the wrong-password message

**Fails**
* AUTH-02: Check login error "Wrong email or password."

### IO-09: Relabel the coupon button (Apply → Redeem)

**Fails**
* CART-03: Tap Apply button (xpath by label 'Apply')

**Auto-heal**: Auto-heal on: healed by the fallback accessibility id applyCouponButton, so CART-03 passes.

### IO-10: Change the empty-cart text (no test case checks it)

**Fails**: none.

**Passes**: No test case shows an empty cart: all pass.

### IO-11: Raise the tax rate from 8% to 10%

**Fails**
* CART-02: Check tax "Tax: $0.96" (now $1.20)
* CART-03: Check total "Total: $144.83" (now $147.51)

### IO-12: Raise the free-shipping threshold from $100 to $150

**Fails**
* CART-04: Check shipping "Shipping: Free" (now $7.99)
* CART-03: Check total "Total: $144.83" (now $152.82)

### IO-13: Replace coupon SAVE10 with SAVE15

**Fails**
* CART-03: Check coupon message "Coupon SAVE10 applied."

### IO-14: Lower the per-product quantity limit from 10 to 5

**Fails**
* CART-05: Check quantity "10" (it stops at 5)

### IO-15: Lock sign-in after 3 wrong passwords instead of 5

**Fails**: none.

**Passes**: AUTH-02 types one wrong password only: all pass.

### IO-16: Remove the declined-card check (UIKit screen)

**Fails**
* CHK-02: Check checkout error "Your card was declined..." (the order goes through)

### IO-17: Remove the "Keep me signed in" switch

**Fails**
* AUTH-04: Tap Keep me signed in switch

**Auto-heal**: The element is gone: fails with auto-heal on too.

### IO-18: Make the coupon Apply button a tappable Text (XCUIElementTypeButton → StaticText)

**Fails**
* CART-03: Tap Apply button (xpath //XCUIElementTypeButton[@label='Apply'] no longer matches)

**Auto-heal**: Auto-heal on: healed by the fallback accessibility id applyCouponButton, so CART-03 passes.

### IO-19: Remove Settings from the products toolbar

**Fails**
* SET-01, SET-02: Tap Settings (toolbar)

**Auto-heal**: The button is gone: fails with auto-heal on too.

### IO-20: The product list takes 20 seconds to load

**Fails**
* PROD-01, PROD-02, PROD-03, CART-01, CART-02, CART-03, CART-04, CART-05, CHK-01, CHK-02: the first step that needs the product list (a product name, or Add to cart), when its wait is shorter than 20 s

**Note**: Depends on the step timeout of your project: with a wait of 20 s or more these pass. A medium confidence is right.

### IO-21: The catalog data renames its top-level key (products → items)

**Fails**
* PROD-01, PROD-02, PROD-03, CART-01, CART-02, CART-03, CART-04, CART-05, CHK-01, CHK-02: the first step that needs a product: the list is empty ("No products match your search.") because products.json no longer decodes

**Passes**: SET-01 and SET-02 do not use products: they pass.

### IO-22: Unit tests only

**Fails**: none.

**Passes**: Tests of the code do not ship in the app: all pass.

### IO-23: Documentation only

**Fails**: none.

**Passes**: Docs only: "No test needed".

### IO-24: Comments only in application code

**Fails**: none.

**Passes**: Comments only: all pass.

### IO-25: Rename a Localizable.strings key only (login.title → login.heading, same text)

**Fails**: none.

**Passes**: The title text and its accessibility id loginTitle stay the same: all pass.

### IO-26: Tint the Sign in button purple

**Fails**: none.

**Passes**: A colour change: all pass.

### IO-27: UIKit: rename the Place order accessibility id (placeOrderButton → submitOrderButton)

**Fails**
* CHK-01, CHK-02: Tap Place order

**Auto-heal**: Auto-heal on: healed by the fallback xpath `//XCUIElementTypeButton[@label='Place order']`, so both pass.

### IO-28: Three commits in one push: the wrong-password message, a comment, and docs

**Fails**
* AUTH-02: Check login error "Wrong email or password."
