import Foundation

/// The product catalog, read from products.json: the same shape the Acme API returns
/// ({"products": [{"id", "name", "category", "price", "inStock"}]}).
enum Catalog {
    /// How long the product list takes to load, like a network call.
    static let loadDelaySeconds = 0.6

    static let categories = ["all", "electronics", "home", "books"]

    private struct Payload: Decodable {
        struct Item: Decodable {
            let id: Int
            let name: String
            let category: String
            let price: Double
            let inStock: Bool
        }
        let products: [Item]
    }

    static let products: [Product] = {
        guard let url = Bundle.main.url(forResource: "products", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let payload = try? JSONDecoder().decode(Payload.self, from: data) else {
            return []
        }
        return payload.products.map {
            Product(id: $0.id, name: $0.name, category: $0.category, price: $0.price, inStock: $0.inStock)
        }
    }()

    static func search(_ query: String, category: String) -> [Product] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        return products.filter { p in
            (category == "all" || p.category == category) && (q.isEmpty || p.name.lowercased().contains(q))
        }
    }
}
