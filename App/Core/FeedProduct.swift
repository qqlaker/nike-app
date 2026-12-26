import Foundation

/// Товар в формате открытого набора из GitHub. Здесь другие названия полей, а цена записана строкой.
struct FeedProduct: Decodable {
    let productId: String
    let title: String
    let description: String
    let category: String
    let price: String
    let imageUrl: URL

    /// Переводит запись в наш обычный Product.
    func toProduct() throws -> Product {
        guard let priceCents = Int(price) else { throw CatalogError.invalidProduct }
        let correction = Self.corrections[productId]
        return Product(
            id: "feed-\(productId)",
            name: correction?.name ?? title.trimmingCharacters(in: .whitespaces),
            subtitle: correction?.subtitle ?? shortDescription,
            category: categoryName,
            priceCents: priceCents,
            imageURL: imageUrl,
            badge: nil
        )
    }

    private var categoryName: String {
        // В наборе худи записаны как футболки.
        if productId == "19" || productId == "20" { return "Hoodies & Pullovers" }
        switch category {
        case "shoes": return "Shoes"
        case "tshirt": return "Tops & T-Shirts"
        case "trousers": return "Pants"
        case "accessories": return "Accessories"
        default: return category
        }
    }

    /// Вместо длинного рекламного текста показываем категорию.
    private var shortDescription: String {
        description.count > 70 ? categoryName : description
    }

    // В наборе подписи некоторых товаров не совпадают с фотографиями. Здесь правильные, ключ — productId.
    private static let corrections: [String: (name: String, subtitle: String)] = [
        "11": ("Nike Dri-FIT", "Men’s Fitness Top"),
        "12": ("Nike Sportswear", "Men’s Black Polo"),
        "13": ("NikeCourt", "Men’s White Polo"),
        "14": ("Jordan Jumpman", "Men’s Short-Sleeve T-Shirt"),
        "15": ("Nike Sportswear", "Men’s Pocket T-Shirt"),
        "16": ("Nike Sportswear", "Men’s Swoosh T-Shirt"),
        "17": ("Jordan Jumpman", "Men’s Graphic T-Shirt"),
        "18": ("Jordan", "Men’s Short-Sleeve T-Shirt"),
        "19": ("Nike Sportswear", "Men’s Full-Zip Hoodie"),
        "20": ("Jordan", "Men’s Graphic Pullover Hoodie"),
        "23": ("Nike Sportswear", "Men’s Joggers"),
        "24": ("Nike Sportswear", "Men’s Swoosh Joggers"),
        "25": ("Jordan", "Men’s Tapered Pants"),
        "26": ("Jordan", "Men’s Fleece Pants"),
        "27": ("Nike NOCTA", "Men’s Track Pants"),
        "28": ("Nike Sportswear", "Men’s Graphic Joggers"),
        "29": ("Nike Dri-FIT", "Men’s Running Shorts"),
        "30": ("FC Barcelona", "Men’s Football Training Pants")
    ]
}
