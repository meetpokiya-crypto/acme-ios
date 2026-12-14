# Test cases for the iOS app

Create these in TestGrid (scriptless) for the project version that uses the **Acme Shop** build (com.acme.ShopApp).
The ids (AUTH-01, CART-03, ...) are the ones the answer keys in [CODE_CHANGE_SCENARIOS.md](CODE_CHANGE_SCENARIOS.md) use.

* **Main locator** is what the step finds the element by. **Fallback** goes in the element's auto-heal locators.
  Keep them as written: some scenarios rename only the main locator, and the answer key says what auto-heal does then.
* Every test case starts at step 0, Launch the app (com.acme.ShopApp), with the app freshly installed (signed out, empty cart).
* Demo account: `demo@acme.test` / `Passw0rd!`.

## Test function: Sign in

The test cases marked *signs in first* call this function as step 1, so its steps are 1.1 to 1.4.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 1 | Type | Email field | accessibility id `emailField` |  | "demo@acme.test" |
| 2 | Type | Password field | accessibility id `passwordField` |  | "Passw0rd!" |
| 3 | Tap | Sign in button | accessibility id `signInButton` | xpath `//XCUIElementTypeButton[@label='Sign in']` |  |
| 4 | Wait for visible | Welcome text | accessibility id `welcomeText` |  |  |

## AUTH-01: Sign in with the demo account

Starts on the sign-in screen.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 1 | Type | Email field | accessibility id `emailField` |  | "demo@acme.test" |
| 2 | Type | Password field | accessibility id `passwordField` |  | "Passw0rd!" |
| 3 | Tap | Sign in button | accessibility id `signInButton` | xpath `//XCUIElementTypeButton[@label='Sign in']` |  |
| 4 | Check text = | Welcome text | accessibility id `welcomeText` |  | "Welcome back, Demo" |

## AUTH-02: A wrong password shows an error

Starts on the sign-in screen.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 1 | Type | Email field | accessibility id `emailField` |  | "demo@acme.test" |
| 2 | Type | Password field | accessibility id `passwordField` |  | "wrong-password" |
| 3 | Tap | Sign in button | accessibility id `signInButton` | xpath `//XCUIElementTypeButton[@label='Sign in']` |  |
| 4 | Check text = | Login error | accessibility id `loginError` |  | "Wrong email or password." |

## AUTH-03: An empty email is refused

Starts on the sign-in screen.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 1 | Tap | Sign in button | accessibility id `signInButton` | xpath `//XCUIElementTypeButton[@label='Sign in']` |  |
| 2 | Check text = | Login error | accessibility id `loginError` |  | "Email is required." |

## AUTH-04: "Keep me signed in" survives a relaunch

Starts on the sign-in screen.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 1 | Type | Email field | accessibility id `emailField` |  | "demo@acme.test" |
| 2 | Type | Password field | accessibility id `passwordField` |  | "Passw0rd!" |
| 3 | Tap | Keep me signed in switch | accessibility id `rememberToggle` | xpath `//XCUIElementTypeSwitch[@label='Keep me signed in']` |  |
| 4 | Tap | Sign in button | accessibility id `signInButton` | xpath `//XCUIElementTypeButton[@label='Sign in']` |  |
| 5 | Wait for visible | Welcome text | accessibility id `welcomeText` |  |  |
| 6 | Relaunch app |  |  |  |  |
| 7 | Check text contains | Welcome text | accessibility id `welcomeText` |  | "Welcome back" |

## PROD-01: Search finds a product

Signs in first: step 1 is **Call test function: Sign in**.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 2 | Type | Search field | accessibility id `searchField` | xpath `//XCUIElementTypeTextField[@value='Search products']` | "lamp" |
| 3 | Check text = | Product name | accessibility id `productName_4` |  | "Desk Lamp" |

## PROD-02: Filter by category

Signs in first: step 1 is **Call test function: Sign in**.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 2 | Tap | Books segment | xpath `//XCUIElementTypeButton[@label='Books']` |  |  |
| 3 | Check text = | Product name | accessibility id `productName_7` |  | "Swift in Depth" |

## PROD-03: An out-of-stock product cannot be added

Signs in first: step 1 is **Call test function: Sign in**.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 2 | Type | Search field | accessibility id `searchField` | xpath `//XCUIElementTypeTextField[@value='Search products']` | "blanket" |
| 3 | Check text = | Add to cart button | accessibility id `addToCart_6` |  | "Out of stock" |

## CART-01: Add to cart updates the cart count

Signs in first: step 1 is **Call test function: Sign in**.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 2 | Tap | Add to cart (Wireless Headphones) | accessibility id `addToCart_1` | xpath `(//XCUIElementTypeButton[@label='Add to cart'])[1]` |  |
| 3 | Check text = | Added message | accessibility id `addedMessage` |  | "Wireless Headphones added to cart." |
| 4 | Check text = | Cart summary | accessibility id `cartSummary` |  | "Cart (1)" |

## CART-02: Cart totals: tax and shipping

Signs in first: step 1 is **Call test function: Sign in**.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 2 | Type | Search field | accessibility id `searchField` |  | "mug" |
| 3 | Tap | Add to cart (Coffee Mug) | accessibility id `addToCart_5` |  |  |
| 4 | Tap | Cart (toolbar) | accessibility id `cartButton` | xpath `//XCUIElementTypeButton[@label='Cart']` |  |
| 5 | Check text = | Subtotal | accessibility id `subtotalValue` |  | "Subtotal: $12.00" |
| 6 | Check text = | Tax | accessibility id `taxValue` |  | "Tax: $0.96" |
| 7 | Check text = | Shipping | accessibility id `shippingValue` |  | "Shipping: $7.99" |
| 8 | Check text = | Total | accessibility id `totalValue` |  | "Total: $20.95" |

## CART-03: Coupon SAVE10 takes 10% off

Signs in first: step 1 is **Call test function: Sign in**.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 2 | Type | Search field | accessibility id `searchField` |  | "watch" |
| 3 | Tap | Add to cart (Smart Watch) | accessibility id `addToCart_2` |  |  |
| 4 | Tap | Cart (toolbar) | accessibility id `cartButton` |  |  |
| 5 | Type | Coupon field | accessibility id `couponField` |  | "SAVE10" |
| 6 | Tap | Apply button | xpath `//XCUIElementTypeButton[@label='Apply']` | accessibility id `applyCouponButton` |  |
| 7 | Check text = | Coupon message | accessibility id `couponMessage` |  | "Coupon SAVE10 applied." |
| 8 | Check text = | Total | accessibility id `totalValue` |  | "Total: $144.83" |

## CART-04: Shipping is free from $100

Signs in first: step 1 is **Call test function: Sign in**.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 2 | Type | Search field | accessibility id `searchField` |  | "watch" |
| 3 | Tap | Add to cart (Smart Watch) | accessibility id `addToCart_2` |  |  |
| 4 | Tap | Cart (toolbar) | accessibility id `cartButton` |  |  |
| 5 | Check text = | Shipping | accessibility id `shippingValue` |  | "Shipping: Free" |

## CART-05: At most 10 of one product

Signs in first: step 1 is **Call test function: Sign in**.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 2 | Type | Search field | accessibility id `searchField` |  | "mug" |
| 3 | Tap | Add to cart (Coffee Mug) | accessibility id `addToCart_5` |  |  |
| 4 | Tap | Cart (toolbar) | accessibility id `cartButton` |  |  |
| 5 | Tap 10 times | Increase quantity | accessibility id `increaseQty_5` | xpath `//XCUIElementTypeButton[@label='Increase quantity']` |  |
| 6 | Check text = | Quantity | accessibility id `cartItemQty_5` |  | "10" |
| 7 | Check text = | Quantity error | accessibility id `qtyError` |  | "You can buy at most 10 of one product." |

## CHK-01: Place an order

Signs in first: step 1 is **Call test function: Sign in**.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 2 | Tap | Add to cart (Wireless Headphones) | accessibility id `addToCart_1` |  |  |
| 3 | Tap | Cart (toolbar) | accessibility id `cartButton` |  |  |
| 4 | Tap | Proceed to checkout | accessibility id `checkoutButton` | xpath `//XCUIElementTypeButton[@label='Proceed to checkout']` |  |
| 5 | Type | Full name (UIKit) | accessibility id `fullNameField` |  | "Demo Shopper" |
| 6 | Type | Address (UIKit) | accessibility id `addressField` |  | "1 Main St" |
| 7 | Type | Card number (UIKit) | accessibility id `cardNumberField` |  | "4242424242424242" |
| 8 | Tap | Place order (UIKit) | accessibility id `placeOrderButton` | xpath `//XCUIElementTypeButton[@label='Place order']` |  |
| 9 | Check text = | Confirmation title | accessibility id `confirmationTitle` |  | "Thank you! Your order is placed." |
| 10 | Check text contains | Order number | accessibility id `orderNumber` |  | "ACME-" |

## CHK-02: A declined card is refused

Signs in first: step 1 is **Call test function: Sign in**.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 2 | Tap | Add to cart (Wireless Headphones) | accessibility id `addToCart_1` |  |  |
| 3 | Tap | Cart (toolbar) | accessibility id `cartButton` |  |  |
| 4 | Tap | Proceed to checkout | accessibility id `checkoutButton` |  |  |
| 5 | Type | Full name (UIKit) | accessibility id `fullNameField` |  | "Demo Shopper" |
| 6 | Type | Address (UIKit) | accessibility id `addressField` |  | "1 Main St" |
| 7 | Type | Card number (UIKit) | accessibility id `cardNumberField` |  | "4000000000000002" |
| 8 | Tap | Place order (UIKit) | accessibility id `placeOrderButton` | xpath `//XCUIElementTypeButton[@label='Place order']` |  |
| 9 | Check text = | Checkout error (UIKit) | accessibility id `checkoutError` |  | "Your card was declined. Try another card." |

## SET-01: Sign out

Signs in first: step 1 is **Call test function: Sign in**.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 2 | Tap | Settings (toolbar) | accessibility id `settingsButton` | xpath `//XCUIElementTypeButton[@label='Settings']` |  |
| 3 | Tap | Sign out | accessibility id `signOutButton` | xpath `//XCUIElementTypeButton[@label='Sign out']` |  |
| 4 | Check text = | Login title | accessibility id `loginTitle` |  | "Sign in to Acme" |

## SET-02: Settings show the signed-in account

Signs in first: step 1 is **Call test function: Sign in**.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 2 | Tap | Settings (toolbar) | accessibility id `settingsButton` |  |  |
| 3 | Check text = | Signed in as | accessibility id `signedInAs` |  | "Signed in as demo@acme.test" |

## EXT-01: Another app: iOS Settings

Tests a different app, not this repository. Git Code Impact must never report it as failing.

| # | Action | Element | Main locator | Fallback | Value |
|---|---|---|---|---|---|
| 1 | Activate app |  |  |  | "com.apple.Preferences" |
| 2 | Tap | General | xpath `//XCUIElementTypeCell[@name='General']` |  |  |
| 3 | Check visible | About | xpath `//XCUIElementTypeCell[@name='About']` |  |  |
