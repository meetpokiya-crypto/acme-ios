#!/usr/bin/env node
// Code-change scenarios for testing Git Code Impact on the iOS app (docs/CODE_CHANGE_SCENARIOS.md has the expected results).
//
//   node scripts/code-change-scenarios.mjs list | show <id> | check | apply <id> [--force]
//
// Each edit replaces text that must occur exactly once in its file, so a scenario never applies half-way.
import fs from 'node:fs';
import path from 'node:path';
import { execSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');

const SCENARIOS = [
    {"id": "IO-01", "group": "Locator", "title": "Rename the Sign in button accessibility id (signInButton → loginButton)", "edits": [["AcmeShop/Views/LoginView.swift", ".accessibilityIdentifier(\"signInButton\")", ".accessibilityIdentifier(\"loginButton\")"]]},
    {"id": "IO-02", "group": "Locator", "title": "Rename the search field accessibility id (searchField → productSearchField)", "edits": [["AcmeShop/Views/ProductsView.swift", ".accessibilityIdentifier(\"searchField\")", ".accessibilityIdentifier(\"productSearchField\")"]]},
    {"id": "IO-03", "group": "Locator", "title": "Rename the order number accessibility id (orderNumber → orderNumberText)", "edits": [["AcmeShop/Views/OrderConfirmationView.swift", ".accessibilityIdentifier(\"orderNumber\")", ".accessibilityIdentifier(\"orderNumberText\")"]]},
    {"id": "IO-04", "group": "Locator", "title": "Rename the Apply coupon accessibility id (applyCouponButton → redeemCouponButton)", "edits": [["AcmeShop/Views/CartView.swift", ".accessibilityIdentifier(\"applyCouponButton\")", ".accessibilityIdentifier(\"redeemCouponButton\")"]]},
    {"id": "IO-05", "group": "Text", "title": "Relabel the Sign in button \"Log in\" (id unchanged)", "edits": [["AcmeShop/en.lproj/Localizable.strings", "\"login.signIn\" = \"Sign in\";", "\"login.signIn\" = \"Log in\";"]]},
    {"id": "IO-06", "group": "Text", "title": "Change the sign-in title (Sign in to Acme → Welcome to Acme)", "edits": [["AcmeShop/en.lproj/Localizable.strings", "\"login.title\" = \"Sign in to Acme\";", "\"login.title\" = \"Welcome to Acme\";"]]},
    {"id": "IO-07", "group": "Text", "title": "Change the greeting (Welcome back → Hi)", "edits": [["AcmeShop/en.lproj/Localizable.strings", "\"products.welcome\" = \"Welcome back, %@\";", "\"products.welcome\" = \"Hi %@\";"]]},
    {"id": "IO-08", "group": "Text", "title": "Change the wrong-password message", "edits": [["AcmeShop/en.lproj/Localizable.strings", "\"error.wrongCredentials\" = \"Wrong email or password.\";", "\"error.wrongCredentials\" = \"That email and password do not match.\";"]]},
    {"id": "IO-09", "group": "Text", "title": "Relabel the coupon button (Apply → Redeem)", "edits": [["AcmeShop/en.lproj/Localizable.strings", "\"cart.apply\" = \"Apply\";", "\"cart.apply\" = \"Redeem\";"]]},
    {"id": "IO-10", "group": "Text", "title": "Change the empty-cart text (no test case checks it)", "edits": [["AcmeShop/en.lproj/Localizable.strings", "\"cart.empty\" = \"Your cart is empty.\";", "\"cart.empty\" = \"Nothing in your cart yet.\";"]]},
    {"id": "IO-11", "group": "Logic", "title": "Raise the tax rate from 8% to 10%", "edits": [["AcmeShop/Data/Pricing.swift", "static let taxRate = 0.08", "static let taxRate = 0.10"]]},
    {"id": "IO-12", "group": "Logic", "title": "Raise the free-shipping threshold from $100 to $150", "edits": [["AcmeShop/Data/Pricing.swift", "static let freeShippingThreshold = 100.0", "static let freeShippingThreshold = 150.0"]]},
    {"id": "IO-13", "group": "Logic", "title": "Replace coupon SAVE10 with SAVE15", "edits": [["AcmeShop/Data/Pricing.swift", "\"SAVE10\": 10,", "\"SAVE15\": 15,"]]},
    {"id": "IO-14", "group": "Logic", "title": "Lower the per-product quantity limit from 10 to 5", "edits": [["AcmeShop/Data/Cart.swift", "static let quantityMax = 10", "static let quantityMax = 5"]]},
    {"id": "IO-15", "group": "Logic", "title": "Lock sign-in after 3 wrong passwords instead of 5", "edits": [["AcmeShop/Data/Session.swift", "static let maxAttempts = 5", "static let maxAttempts = 3"]]},
    {"id": "IO-16", "group": "Logic", "title": "Remove the declined-card check (UIKit screen)", "edits": [["AcmeShop/Views/CheckoutViewController.swift", "        } else if Validators.declinedCards.contains(card) {\n            error = L(\"error.cardDeclined\")\n", ""]]},
    {"id": "IO-17", "group": "Visibility", "title": "Remove the \"Keep me signed in\" switch", "edits": [["AcmeShop/Views/LoginView.swift", "                Toggle(L(\"login.remember\"), isOn: $remember)\n                    .accessibilityIdentifier(\"rememberToggle\")\n\n", ""]]},
    {"id": "IO-18", "group": "Widget", "title": "Make the coupon Apply button a tappable Text (XCUIElementTypeButton → StaticText)", "edits": [["AcmeShop/Views/CartView.swift", "                        Button(L(\"cart.apply\")) {", "                        Text(L(\"cart.apply\")).onTapGesture {"], ["AcmeShop/Views/CartView.swift", "                        .buttonStyle(.bordered)\n                        .accessibilityIdentifier(\"applyCouponButton\")", "                        .foregroundStyle(.tint)\n                        .accessibilityIdentifier(\"applyCouponButton\")"]]},
    {"id": "IO-19", "group": "Navigation", "title": "Remove Settings from the products toolbar", "edits": [["AcmeShop/Views/ProductsView.swift", "            ToolbarItem(placement: .topBarTrailing) {\n                Button(L(\"menu.settings\")) { app.path.append(.settings) }\n                    .accessibilityIdentifier(\"settingsButton\")\n            }\n", ""]]},
    {"id": "IO-20", "group": "Timing", "title": "The product list takes 20 seconds to load", "edits": [["AcmeShop/Data/Catalog.swift", "static let loadDelaySeconds = 0.6", "static let loadDelaySeconds = 20.0"]]},
    {"id": "IO-21", "group": "API contract", "title": "The catalog data renames its top-level key (products → items)", "edits": [["AcmeShop/Resources/products.json", "\"products\": [", "\"items\": ["]]},
    {"id": "IO-22", "group": "No impact", "title": "Unit tests only", "edits": [["AcmeShopTests/PricingTests.swift", "    func testSave10TakesTenPercentOff() {", "    func testMoneyHasTwoDecimals() {\n        XCTAssertEqual(Pricing.money(12), \"$12.00\")\n    }\n\n    func testSave10TakesTenPercentOff() {"]]},
    {"id": "IO-23", "group": "No impact", "title": "Documentation only", "edits": [["README.md", "# Acme Shop for iOS", "# Acme Shop for iOS\n\n> Docs-only change for the Git Code Impact test."]], "create": ["docs/release-notes.md", "# Release notes\n\n- 1.0.1: documentation update.\n"]},
    {"id": "IO-24", "group": "No impact", "title": "Comments only in application code", "edits": [["AcmeShop/Data/Pricing.swift", "    static func money(_ value: Double) -> String {", "    // Always US dollars with two decimals, whatever the device locale.\n    static func money(_ value: Double) -> String {"]]},
    {"id": "IO-25", "group": "No impact", "title": "Rename a Localizable.strings key only (login.title → login.heading, same text)", "edits": [["AcmeShop/en.lproj/Localizable.strings", "\"login.title\" = ", "\"login.heading\" = "], ["AcmeShop/Views/LoginView.swift", "Text(L(\"login.title\"))", "Text(L(\"login.heading\"))"]]},
    {"id": "IO-26", "group": "No impact", "title": "Tint the Sign in button purple", "edits": [["AcmeShop/Views/LoginView.swift", "                    .buttonStyle(.borderedProminent)\n", "                    .buttonStyle(.borderedProminent)\n                    .tint(.purple)\n"]]},
    {"id": "IO-27", "group": "Locator", "title": "UIKit: rename the Place order accessibility id (placeOrderButton → submitOrderButton)", "edits": [["AcmeShop/Views/CheckoutViewController.swift", "placeOrderButton.accessibilityIdentifier = \"placeOrderButton\"", "placeOrderButton.accessibilityIdentifier = \"submitOrderButton\""]]},
    {"id": "IO-28", "group": "Mixed push", "title": "Three commits in one push: the wrong-password message, a comment, and docs", "commits": [{"message": "Login: friendlier wrong-password message", "edits": [["AcmeShop/en.lproj/Localizable.strings", "\"error.wrongCredentials\" = \"Wrong email or password.\";", "\"error.wrongCredentials\" = \"That email and password do not match.\";"]]}, {"message": "Cart: comment the coupon rule", "edits": [["AcmeShop/Data/Cart.swift", "    /// True when the code is a known coupon.", "    /// True when the code is a known coupon (case and spaces do not matter)."]]}, {"message": "Docs: note the login message", "create": ["docs/login-notes.md", "# Login notes\n\nThe wrong-password text is error.wrongCredentials in Localizable.strings.\n"]}]},
];

const read = (f) => fs.readFileSync(path.join(ROOT, f), 'utf8');
const write = (f, s) => { fs.mkdirSync(path.dirname(path.join(ROOT, f)), { recursive: true }); fs.writeFileSync(path.join(ROOT, f), s); };
const count = (s, needle) => s.split(needle).length - 1;

function steps(sc) {
    return sc.commits || [{ message: sc.title, edits: sc.edits, create: sc.create, rename: sc.rename, removeBlock: sc.removeBlock }];
}

/** Problems that stop the scenario from applying to the current tree. */
function problems(sc) {
    const out = [];
    for (const step of steps(sc)) {
        if (step.rename) {
            if (!fs.existsSync(path.join(ROOT, step.rename[0]))) out.push(`missing ${step.rename[0]}`);
            if (fs.existsSync(path.join(ROOT, step.rename[1]))) out.push(`${step.rename[1]} already exists`);
        }
        for (const [file, find] of step.edits || []) {
            if (!fs.existsSync(path.join(ROOT, file))) { out.push(`missing ${file}`); continue; }
            const n = count(read(file), find);
            if (n !== 1) out.push(`${file}: text found ${n} times (needs exactly 1): ${JSON.stringify(find.slice(0, 70))}`);
        }
        if (step.removeBlock) {
            const [file, start, end] = step.removeBlock;
            const s = read(file);
            if (count(s, start) !== 1) out.push(`${file}: block start found ${count(s, start)} times`);
            else if (s.indexOf(end, s.indexOf(start)) < 0) out.push(`${file}: block end not found`);
        }
        if (step.create && fs.existsSync(path.join(ROOT, step.create[0]))) out.push(`${step.create[0]} already exists`);
    }
    return out;
}

function applyStep(step) {
    if (step.rename) fs.renameSync(path.join(ROOT, step.rename[0]), path.join(ROOT, step.rename[1]));
    for (const [file, find, replace] of step.edits || []) write(file, read(file).replace(find, () => replace));
    if (step.removeBlock) {
        const [file, start, end] = step.removeBlock;
        const s = read(file);
        const i = s.indexOf(start);
        const j = s.indexOf(end, i) + end.length;
        write(file, s.slice(0, i) + s.slice(j));
    }
    if (step.create) write(step.create[0], step.create[1]);
}

function touched(step) {
    const files = new Set();
    if (step.rename) step.rename.forEach((f) => files.add(f));
    for (const [file] of step.edits || []) files.add(file);
    if (step.removeBlock) files.add(step.removeBlock[0]);
    if (step.create) files.add(step.create[0]);
    return [...files];
}

function find(id) {
    const sc = SCENARIOS.find((s) => s.id.toLowerCase() === String(id || '').toLowerCase());
    if (!sc) {
        console.error(`Unknown scenario "${id}". Run: node scripts/code-change-scenarios.mjs list`);
        process.exit(1);
    }
    return sc;
}

function howToPush(sc) {
    const lines = [];
    for (const step of steps(sc)) {
        lines.push(`  git add -A ${touched(step).join(' ')}`);
        lines.push(`  git commit -m ${JSON.stringify(`${sc.id}: ${step.message}`)}`);
    }
    lines.push('  git push');
    return lines.join('\n');
}

const [cmd, arg] = process.argv.slice(2);
if (cmd === 'list' || !cmd) {
    for (const s of SCENARIOS) console.log(`${s.id}  ${s.group.padEnd(14)} ${s.title}`);
} else if (cmd === 'show') {
    const sc = find(arg);
    console.log(`${sc.id}: ${sc.title}\n`);
    for (const step of steps(sc)) {
        console.log(`Commit: ${step.message}`);
        if (step.rename) console.log(`  rename ${step.rename[0]} -> ${step.rename[1]}`);
        for (const [file, a, b] of step.edits || []) console.log(`  ${file}\n    - ${a.replace(/\n/g, '\n      ')}\n    + ${b.replace(/\n/g, '\n      ') || '(removed)'}`);
        if (step.removeBlock) console.log(`  ${step.removeBlock[0]}: remove the block starting ${JSON.stringify(step.removeBlock[1].trim())}`);
        if (step.create) console.log(`  create ${step.create[0]}`);
    }
    console.log(`\nAfter apply, push it with:\n${howToPush(sc)}`);
} else if (cmd === 'check') {
    let bad = 0;
    for (const sc of SCENARIOS) {
        const p = problems(sc);
        if (p.length) { bad++; console.log(`${sc.id} cannot apply:\n  ${p.join('\n  ')}`); }
    }
    console.log(bad ? `${bad} scenario(s) need updating.` : `All ${SCENARIOS.length} scenarios apply to this tree.`);
    process.exit(bad ? 1 : 0);
} else if (cmd === 'apply') {
    const sc = find(arg);
    const dirty = execSync('git status --porcelain', { cwd: ROOT }).toString().trim();
    if (dirty && !process.argv.includes('--force')) {
        console.error('The working tree has changes. Commit, stash or discard them first (or pass --force).');
        process.exit(1);
    }
    const p = problems(sc);
    if (p.length) {
        console.error(`${sc.id} cannot apply:\n  ${p.join('\n  ')}`);
        process.exit(1);
    }
    if (sc.commits) {
        // A multi-commit scenario: apply and commit each step, so one push carries several commits.
        for (const step of sc.commits) {
            applyStep(step);
            execSync(`git add -A ${touched(step).join(' ')}`, { cwd: ROOT });
            execSync(`git commit -q -m ${JSON.stringify(`${sc.id}: ${step.message}`)}`, { cwd: ROOT });
        }
        console.log(`${sc.id} committed as ${sc.commits.length} commits. Push them together with:\n  git push`);
    } else {
        applyStep(steps(sc)[0]);
        console.log(`${sc.id} applied: ${sc.title}\nReview with "git diff", then push it with:\n${howToPush(sc)}`);
    }
    console.log('\nTo undo after the review:\n  git revert --no-edit HEAD' + (sc.commits ? `~${sc.commits.length}..HEAD` : '') + '\n  git push');
} else {
    console.error('Commands: list | show <id> | check | apply <id> [--force]');
    process.exit(1);
}
