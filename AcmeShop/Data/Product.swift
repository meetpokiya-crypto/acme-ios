import Foundation

struct Product: Identifiable, Hashable {
    let id: Int
    let name: String
    let category: String
    let price: Double
    let inStock: Bool
}
