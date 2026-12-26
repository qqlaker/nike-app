import Foundation

/// Один товар. Названия полей совпадают с Catalog/products.json.
struct Product: Decodable, Identifiable, Hashable {
    let id: String
    let name: String
    let subtitle: String
    let category: String
    let priceCents: Int
    let imageURL: URL
    let badge: String? // «?» значит, что метки может не быть.

    /// 4097 → «US$40.97», 8500 → «US$85».
    var price: String {
        let dollars = priceCents / 100
        let cents = priceCents % 100
        return cents == 0 ? "US$\(dollars)" : String(format: "US$%d.%02d", dollars, cents)
    }
}

/// Загруженный список товаров. Он не меняется: фильтр и избранное только выбирают из него нужное.
struct Catalog {
    static let allCategory = "All"

    let products: [Product]

    /// Категории без повторов, в том порядке, в котором они встречаются в списке.
    var categories: [String] {
        var result: [String] = []
        for product in products where !result.contains(product.category) {
            result.append(product.category)
        }
        return result
    }

    func products(in category: String) -> [Product] {
        if category == Catalog.allCategory { return products }
        return products.filter { $0.category == category }
    }

    func products(withIDs ids: Set<String>) -> [Product] {
        products.filter { ids.contains($0.id) }
    }
}

extension Set {
    /// Добавляет элемент, а если он уже есть — убирает. Нужно для интересов и избранного.
    mutating func toggle(_ element: Element) {
        if contains(element) {
            remove(element)
        } else {
            insert(element)
        }
    }
}
