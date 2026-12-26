import SwiftUI

/// Вкладка Home: категории и сетка товаров.
struct HomePage: View {
    @EnvironmentObject private var store: CatalogStore

    var body: some View {
        CatalogLoader { catalog in
            let products = catalog.products(in: store.selectedCategory)
            VStack(spacing: 0) {
                UnderlinedPicker(options: [Catalog.allCategory] + catalog.categories,
                                 selection: $store.selectedCategory)
                Divider()
                if products.isEmpty {
                    MessageView(icon: "shippingbox", title: "No products",
                                text: "Check back later for new arrivals.")
                } else {
                    ProductGrid(products: products)
                        .id(store.selectedCategory) // Новая категория открывается с начала списка.
                }
            }
        }
        .catalogScreen(title: "Best Sellers")
    }
}

/// Вкладка Favorites: та же сетка, но только с отмеченными товарами.
struct FavoritesPage: View {
    @EnvironmentObject private var store: CatalogStore

    var body: some View {
        Group {
            if store.favoriteIDs.isEmpty {
                emptyMessage // Каталог для этого сообщения не нужен.
            } else {
                CatalogLoader { catalog in
                    let products = catalog.products(withIDs: store.favoriteIDs)
                    if products.isEmpty {
                        emptyMessage
                    } else {
                        ProductGrid(products: products)
                    }
                }
            }
        }
        .catalogScreen(title: "Favorites")
    }

    private var emptyMessage: some View {
        MessageView(icon: "heart", title: "No favorites yet",
                    text: "Tap the heart on a product in Home to save it here.")
    }
}

/// Показывает загрузку или ошибку, а когда каталог готов — переданное содержимое.
private struct CatalogLoader<Content: View>: View {
    @EnvironmentObject private var store: CatalogStore
    @ViewBuilder let content: (Catalog) -> Content

    var body: some View {
        switch store.state {
        case .notLoaded, .loading:
            ProgressView("Loading products…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed(let reason):
            MessageView(icon: "exclamationmark.circle", title: "Can’t load products",
                        text: reason, onRetry: store.load)
        case .loaded(let catalog):
            content(catalog)
        }
    }
}

/// Сообщение по центру экрана. Кнопка появляется, только если передано действие onRetry.
private struct MessageView: View {
    let icon: String
    let title: String
    let text: String
    var onRetry: (() -> Void)?

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon).font(.system(size: 36, weight: .light))
            Text(title).font(.title2.weight(.semibold))
            Text(text)
                .multilineTextAlignment(.center)
                .foregroundStyle(Palette.secondary)
                .frame(maxWidth: 270)
            if let onRetry {
                Button("Try Again", action: onRetry)
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Прокручиваемая сетка в две колонки. LazyVGrid создаёт только видимые ячейки.
private struct ProductGrid: View {
    let products: [Product]

    private let column = GridItem(.flexible(minimum: 0), spacing: 4, alignment: .top)

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [column, column], spacing: 30) {
                ForEach(products) { product in
                    ProductCell(product: product)
                }
            }
            .padding(.bottom, 28)
        }
    }
}

private struct ProductCell: View {
    let product: Product

    var body: some View {
        // Сердечко лежит поверх ссылки, поэтому нажатие на него не открывает карточку.
        ZStack(alignment: .topTrailing) {
            NavigationLink(value: product) {
                VStack(alignment: .leading, spacing: 12) {
                    ProductImage(url: product.imageURL)
                        .aspectRatio(1, contentMode: .fit)
                    ProductInfo(product: product)
                        .padding(.horizontal, 12)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("product-\(product.id)")

            FavoriteButton(product: product)
                .padding(2)
        }
    }
}

/// Сердечко. Используется в сетке и в карточке товара.
struct FavoriteButton: View {
    let product: Product
    @EnvironmentObject private var store: CatalogStore

    var body: some View {
        let isFavorite = store.favoriteIDs.contains(product.id)
        Button {
            store.toggleFavorite(product)
        } label: {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Palette.ink)
                .frame(width: 32, height: 32)
                .background(.white.opacity(0.94), in: Circle())
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isFavorite ? "Remove \(product.name) from favorites" : "Save \(product.name) to favorites")
        .accessibilityAddTraits(isFavorite ? .isSelected : [])
        .accessibilityIdentifier("heart-\(product.id)")
    }
}

/// Метка, название, описание и цена. В карточке товара (isLarge) текст крупнее и не обрезается.
struct ProductInfo: View {
    let product: Product
    var isLarge = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let badge = product.badge {
                Text(badge)
                    .fontWeight(.medium)
                    .foregroundStyle(Palette.badge)
            }
            Text(product.name)
                .font(isLarge ? .title2 : .subheadline)
                .fontWeight(.semibold)
                .lineLimit(isLarge ? nil : 2)
            Text(product.subtitle)
                .foregroundStyle(Palette.secondary)
                .lineLimit(isLarge ? nil : 2)
            Text(product.price)
                .fontWeight(.semibold)
        }
        .font(isLarge ? .body : .subheadline)
        .foregroundStyle(Palette.ink)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private extension View {
    /// Общее оформление Home и Favorites. Нажатие на товар открывает его карточку.
    func catalogScreen(title: String) -> some View {
        background(.white)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Product.self) { product in
                ProductDetail(product: product)
            }
    }
}
