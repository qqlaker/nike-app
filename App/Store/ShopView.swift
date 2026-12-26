import SwiftUI

/// Вкладка Shop. Все фото и надписи хранятся в приложении, сеть не нужна.
struct ShopView: View {
    let onSelect: (String) -> Void // Сообщает, какую категорию открыть в Home.

    @State private var audience = "Men"

    var body: some View {
        GeometryReader { screen in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Shop")
                        .font(.largeTitle.weight(.medium))
                        .tracking(-1)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.horizontal, 18)
                        .padding(.top, 36)
                        .padding(.bottom, 12)

                    UnderlinedPicker(options: ["Men", "Women", "Kids"], selection: $audience)

                    Text("Must-Haves, Best Sellers & More")
                        .font(.title3.weight(.semibold))
                        .tracking(-0.45)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 26)

                    highlights(cardWidth: screen.size.width * 0.59)
                        .padding(.bottom, 38)
                    banners
                }
                .buttonStyle(.plain)
                .foregroundStyle(Palette.ink)
            }
        }
        .background(.white)
    }

    /// Подборка, которая прокручивается вбок.
    private func highlights(cardWidth: CGFloat) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 5) {
                ForEach(ShopItem.highlights(for: audience)) { item in
                    Button {
                        onSelect(item.category)
                    } label: {
                        VStack(alignment: .leading, spacing: 14) {
                            LocalPhoto(name: item.photo)
                                .aspectRatio(1, contentMode: .fit)
                            Text(item.title)
                                .font(.subheadline.weight(.medium))
                        }
                        .frame(width: cardWidth, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                }
            }
            .padding(.horizontal, 18)
        }
        .id(audience) // Новая подборка открывается с первой карточки.
    }

    /// Широкие баннеры друг под другом.
    private var banners: some View {
        VStack(spacing: 4) {
            ForEach(ShopItem.banners(for: audience)) { item in
                Button {
                    onSelect(item.category)
                } label: {
                    LocalPhoto(name: item.photo)
                        .aspectRatio(3.3, contentMode: .fit)
                        .overlay {
                            LinearGradient(colors: [.black.opacity(0.58), .clear],
                                           startPoint: .leading, endPoint: .trailing)
                        }
                        .overlay(alignment: .leading) {
                            Text(item.title)
                                .font(.title3.weight(.semibold))
                                .tracking(-0.4)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 18)
                        }
                }
                .accessibilityLabel(item.title)
            }
        }
    }
}

/// Карточка или баннер витрины: надпись, фото и категория, которую они открывают.
private struct ShopItem: Identifiable {
    let title: String
    let photo: String
    let category: String

    var id: String { photo }

    static func highlights(for audience: String) -> [ShopItem] {
        switch audience {
        case "Women":
            return [
                ShopItem(title: "Best Sellers", photo: "WhiteShoes", category: "Shoes"),
                ShopItem(title: "Featured in Nike Air", photo: "WomensAir", category: "All"),
                ShopItem(title: "Training Essentials", photo: "WomensTraining", category: "Tops & T-Shirts")
            ]
        case "Kids":
            return [
                ShopItem(title: "Best Sellers", photo: "KidsAir", category: "Shoes"),
                ShopItem(title: "Basketball", photo: "KidsBasketball", category: "All"),
                ShopItem(title: "Made for Play", photo: "KidsPlay", category: "Tops & T-Shirts")
            ]
        default:
            return [
                ShopItem(title: "Best Sellers", photo: "Court", category: "Shoes"),
                ShopItem(title: "Featured in Nike Air", photo: "MensAir", category: "All"),
                ShopItem(title: "Training Essentials", photo: "MensTraining", category: "Tops & T-Shirts")
            ]
        }
    }

    static func banners(for audience: String) -> [ShopItem] {
        // Надписи одинаковые, меняются только фотографии.
        let photos: [String]
        switch audience {
        case "Women": photos = ["Road", "WomensShoes", "WomensTops", "Duffle"]
        case "Kids": photos = ["Field", "KidsShoes", "KidsTops", "KidsBags"]
        default: photos = ["Track", "BlackShoes", "MensTops", "Duffle"]
        }
        return [
            ShopItem(title: "New & Featured", photo: photos[0], category: "All"),
            ShopItem(title: "Shoes", photo: photos[1], category: "Shoes"),
            ShopItem(title: "Tops & T-Shirts", photo: photos[2], category: "Tops & T-Shirts"),
            ShopItem(title: "Accessories", photo: photos[3], category: "Accessories")
        ]
    }
}
