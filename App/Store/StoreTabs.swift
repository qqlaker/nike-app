import SwiftUI

/// Три вкладки магазина. После онбординга открывается Shop.
struct StoreTabs: View {
    private enum Page { case home, shop, favorites }

    @State private var page = Page.shop
    @State private var homePath: [Product] = [] // Открытые карточки во вкладке Home.
    @StateObject private var store = CatalogStore()

    var body: some View {
        TabView(selection: $page) {
            // NavigationStack открывает карточку товара и добавляет кнопку «Назад».
            NavigationStack(path: $homePath) { HomePage() }
                .tabItem { Label("Home", systemImage: "house") }
                .tag(Page.home)

            ShopView(onSelect: openHome)
                .tabItem { Label("Shop", systemImage: "magnifyingglass") }
                .tag(Page.shop)

            NavigationStack { FavoritesPage() }
                .tabItem { Label("Favorites", systemImage: "heart") }
                .tag(Page.favorites)
        }
        .environmentObject(store) // Теперь store доступен всем экранам внутри вкладок.
        .tint(Palette.ink)
        .onChange(of: page) { newPage in
            // Каталог загружается, только когда он впервые понадобился.
            let needsCatalog = newPage == .home || (newPage == .favorites && !store.favoriteIDs.isEmpty)
            if needsCatalog { store.loadIfNeeded() }
        }
    }

    /// Нажатие на подборку или баннер в Shop открывает Home с нужной категорией.
    private func openHome(category: String) {
        homePath = []
        store.selectCategory(category)
        page = .home
    }
}
