import SwiftUI

struct ProductsView: View {
    @Environment(AppState.self) private var app
    @State private var query = ""
    @State private var category = "all"
    @State private var loaded = false
    @State private var addedMessage: String?

    private var products: [Product] { Catalog.search(query, category: category) }

    var body: some View {
        List {
            Section {
                Text(String(format: L("products.welcome"), Session.firstName))
                    .font(.headline)
                    .accessibilityIdentifier("welcomeText")

                TextField(L("products.search"), text: $query)
                    .textInputAutocapitalization(.never)
                    .accessibilityIdentifier("searchField")

                Picker("Category", selection: $category) {
                    ForEach(Catalog.categories, id: \.self) { c in
                        Text(L("products.category." + c)).tag(c)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("categoryPicker")

                Text(String(format: L("products.cartSummary"), app.cart.itemCount))
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("cartSummary")

                if let addedMessage {
                    Text(addedMessage)
                        .foregroundStyle(.green)
                        .accessibilityIdentifier("addedMessage")
                }
            }

            Section {
                if !loaded {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .accessibilityIdentifier("loadingIndicator")
                } else if products.isEmpty {
                    Text(L("products.noResults"))
                        .accessibilityIdentifier("emptyResults")
                } else {
                    ForEach(products) { product in
                        ProductRow(product: product) {
                            if app.cart.add(product) {
                                addedMessage = String(format: L("products.added"), product.name)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(L("products.title"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(L("menu.cart")) { app.path.append(.cart) }
                    .accessibilityIdentifier("cartButton")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(L("menu.settings")) { app.path.append(.settings) }
                    .accessibilityIdentifier("settingsButton")
            }
        }
        .task {
            // The list loads like a network call: the spinner first, then the products.
            try? await Task.sleep(for: .seconds(Catalog.loadDelaySeconds))
            loaded = true
        }
    }
}

struct ProductRow: View {
    let product: Product
    let onAdd: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(product.name)
                    .accessibilityIdentifier("productName_\(product.id)")
                Text(Pricing.money(product.price))
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("productPrice_\(product.id)")
            }
            Spacer()
            Button(product.inStock ? L("products.addToCart") : L("products.outOfStock"), action: onAdd)
                .buttonStyle(.bordered)
                .disabled(!product.inStock)
                .accessibilityIdentifier("addToCart_\(product.id)")
        }
    }
}
