import SwiftUI

/// Фото товара из сети: сначала индикатор, затем фото. При ошибке остаётся серая заглушка.
struct ProductImage: View {
    let url: URL
    var mode: ContentMode = .fill

    @State private var image: UIImage?
    @State private var hasFailed = false

    var body: some View {
        Palette.surface
            .overlay {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: mode)
                        .accessibilityLabel("Product photo")
                } else if hasFailed {
                    Image(systemName: "photo")
                        .font(.title2)
                        .foregroundStyle(Palette.secondary)
                        .accessibilityLabel("Photo unavailable")
                } else {
                    ProgressView()
                        .accessibilityLabel("Loading photo")
                }
            }
            .clipped()
            .contentShape(Rectangle())
            // Загрузка начинается, когда фото появилось на экране, и отменяется, когда его прокрутили.
            .task(id: url) { await load() }
    }

    private func load() async {
        image = ImageLoader.cachedImage(for: url)
        hasFailed = false
        if image != nil { return }

        let loaded = try? await ImageLoader.load(url)
        if Task.isCancelled { return } // Ячейка уже не нужна, поэтому чужое фото в неё не попадёт.
        image = loaded
        hasFailed = loaded == nil
    }
}

/// Скачивает фото и запоминает их, чтобы не загружать повторно при прокрутке.
private enum ImageLoader {
    private static let cache: NSCache<NSURL, UIImage> = {
        let cache = NSCache<NSURL, UIImage>()
        cache.totalCostLimit = 100 * 1024 * 1024 // Не больше 100 МБ памяти.
        return cache
    }()

    static func cachedImage(for url: URL) -> UIImage? {
        cache.object(forKey: url as NSURL)
    }

    static func load(_ url: URL) async throws -> UIImage {
        let (data, response) = try await URLSession.shared.data(from: url)
        // byPreparingForDisplay готовит картинку в фоне, поэтому прокрутка остаётся плавной.
        guard (response as? HTTPURLResponse)?.statusCode == 200,
              let image = await UIImage(data: data)?.byPreparingForDisplay()
        else { throw URLError(.cannotDecodeContentData) }

        let bytes = Int(image.size.width * image.size.height) * 4 // 4 байта на точку.
        cache.setObject(image, forKey: url as NSURL, cost: bytes)
        return image
    }
}
