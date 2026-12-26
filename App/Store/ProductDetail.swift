import SwiftUI

/// Карточка товара: крупное фото, описание и лента товаров той же категории.
struct ProductDetail: View {
    @EnvironmentObject private var store: CatalogStore
    @State var product: Product // Меняется при нажатии на миниатюру внизу.

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(spacing: 0) {
                    ProductImage(url: product.imageURL, mode: .fit)
                        .aspectRatio(0.82, contentMode: .fit)
                        .accessibilityIdentifier("detail-\(product.id)")
                        .id("photo")

                    HStack(alignment: .top) {
                        ProductInfo(product: product, isLarge: true)
                        FavoriteButton(product: product)
                    }
                    .padding(20)

                    if sameCategory.count > 1 {
                        Text("More in \(product.category)")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 12)
                        thumbnails { selected in
                            product = selected
                            scroll.scrollTo("photo", anchor: .top)
                        }
                    }
                }
            }
        }
        .navigationTitle(product.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var sameCategory: [Product] {
        guard case .loaded(let catalog) = store.state else { return [] }
        return catalog.products(in: product.category)
    }

    private func thumbnails(onSelect: @escaping (Product) -> Void) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 4) {
                ForEach(sameCategory) { item in
                    let isCurrent = item == product
                    Button {
                        onSelect(item)
                    } label: {
                        ProductImage(url: item.imageURL)
                            .frame(width: 116, height: 116)
                            .border(isCurrent ? Palette.ink : .clear, width: 1.5)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.name)
                    .accessibilityAddTraits(isCurrent ? .isSelected : [])
                }
            }
        }
        .frame(height: 116)
        .padding(.bottom, 24)
    }
}
