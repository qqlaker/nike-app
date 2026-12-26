import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking // Нужно только для запуска тестов на Linux.
#endif

enum CatalogError: Error, Equatable {
    case badStatus(Int)
    case invalidProduct
}

/// Загружает список товаров из сети.
struct CatalogClient {
    // Прямая ссылка на products.json в репозитории на GitHub.
    static let catalogURL = URL(string: "https://raw.githubusercontent.com/qqlaker/nike-catalog-data/main/products.json")!

    var url = catalogURL

    /// Настройки для приложения. UI-тест ошибки подставляет недоступный адрес через переменную CATALOG_URL.
    static func forApp() -> CatalogClient {
        if let address = ProcessInfo.processInfo.environment["CATALOG_URL"],
           let testURL = URL(string: address) {
            return CatalogClient(url: testURL)
        }
        return CatalogClient()
    }

    // async — функция ждёт ответа сети и не блокирует экран.
    // throws — функция может завершиться ошибкой, её обработает CatalogStore.
    func fetch() async throws -> Catalog {
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        let (data, response) = try await URLSession.shared.data(for: request)
        return Catalog(products: try Self.decode(data, response: response))
    }

    /// Проверяет код ответа сервера, разбирает JSON и проверяет товары.
    static func decode(_ data: Data, response: URLResponse) throws -> [Product] {
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else { throw CatalogError.badStatus(status) }

        let products = try JSONDecoder().decode([Product].self, from: data)
        let uniqueIDs = Set(products.map { $0.id })
        guard uniqueIDs.count == products.count, products.allSatisfy(isValid) else {
            throw CatalogError.invalidProduct
        }
        return products
    }

    /// Не пропускает товары с пустыми полями, отрицательной ценой или плохой ссылкой.
    private static func isValid(_ product: Product) -> Bool {
        let texts = [product.id, product.name, product.subtitle, product.category]
        let hasEmptyText = texts.contains { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        return !hasEmptyText
            && product.category != Catalog.allCategory
            && product.priceCents >= 0
            && product.imageURL.scheme == "https"
    }
}
