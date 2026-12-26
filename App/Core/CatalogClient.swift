import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking // Нужно только для запуска тестов на Linux.
#endif

enum CatalogError: Error, Equatable {
    case badStatus(Int)
    case invalidProduct
}

/// Загружает каталог: 40 товаров по сети и 17 товаров с макетов из файла products.json.
struct CatalogClient {
    // Адрес ведёт на определённую версию файла, поэтому данные не изменятся неожиданно.
    static let feedURL = URL(string: "https://raw.githubusercontent.com/yashraj-shitole/NIKE_ProductsAPI/a6a928b3d9ef42fdfb9243b2ebd730b8d6d5b9bb/allproducts.json")!

    var url = feedURL
    var localFile: URL?

    /// Настройки для приложения. Переменная CATALOG_URL в схеме Xcode заменяет весь каталог.
    static func forApp() -> CatalogClient {
        if let address = ProcessInfo.processInfo.environment["CATALOG_URL"],
           let customURL = URL(string: address) {
            return CatalogClient(url: customURL)
        }
        return CatalogClient(localFile: Bundle.main.url(forResource: "products", withExtension: "json"))
    }

    // async — функция ждёт ответа сети и не блокирует экран.
    // throws — функция может завершиться ошибкой, её обработает CatalogStore.
    func fetch() async throws -> Catalog {
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        let (data, response) = try await URLSession.shared.data(for: request)
        let networkProducts = try Self.decode(data, response: response)

        guard let localFile else { return Catalog(products: networkProducts) }
        let localProducts = try Self.decode(Data(contentsOf: localFile))
        let allProducts = localProducts + networkProducts
        try Self.validate(allProducts)
        return Catalog(products: allProducts)
    }

    /// Сначала проверяет код ответа сервера, затем разбирает JSON.
    static func decode(_ data: Data, response: URLResponse) throws -> [Product] {
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else { throw CatalogError.badStatus(status) }
        return try decode(data)
    }

    /// Понимает два формата: наш products.json и открытый набор из GitHub.
    static func decode(_ data: Data) throws -> [Product] {
        let decoder = JSONDecoder()
        let products: [Product]
        if let ownFormat = try? decoder.decode([Product].self, from: data) {
            products = ownFormat
        } else {
            let feed = try decoder.decode([FeedProduct].self, from: data)
            products = try feed.map { try $0.toProduct() }
        }
        try validate(products)
        return products
    }

    /// Не пропускает товары с пустыми полями, неверной ценой, плохой ссылкой или одинаковыми id.
    private static func validate(_ products: [Product]) throws {
        let uniqueIDs = Set(products.map { $0.id })
        guard uniqueIDs.count == products.count, products.allSatisfy(isValid) else {
            throw CatalogError.invalidProduct
        }
    }

    private static func isValid(_ product: Product) -> Bool {
        let texts = [product.id, product.name, product.subtitle, product.category]
        let hasEmptyText = texts.contains { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        return !hasEmptyText
            && product.category != Catalog.allCategory
            && product.priceCents >= 0
            && product.imageURL.scheme == "https"
    }
}
