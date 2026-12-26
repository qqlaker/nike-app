import SwiftUI

/// Общие данные магазина: каталог, выбранная категория и избранное.
/// Когда меняется поле с @Published, экраны, которые его используют, обновляются сами.
@MainActor // Весь код класса работает в главном потоке, как требует интерфейс.
final class CatalogStore: ObservableObject {
    enum State {
        case notLoaded
        case loading
        case loaded(Catalog)
        case failed(String) // Текст ошибки для экрана.
    }

    @Published private(set) var state = State.notLoaded
    @Published private(set) var favoriteIDs: Set<String>
    @Published var selectedCategory = Catalog.allCategory

    // Избранное хранится в памяти телефона под этим ключом.
    private let favoritesKey = "favoriteProductIDs"
    // UI-тесты запускаются с этим параметром, чтобы не менять избранное пользователя.
    private let savesFavorites = !ProcessInfo.processInfo.arguments.contains("-ephemeral-favorites")

    init() {
        let saved = savesFavorites ? UserDefaults.standard.stringArray(forKey: favoritesKey) : nil
        favoriteIDs = Set(saved ?? [])
    }

    func toggleFavorite(_ product: Product) {
        favoriteIDs.toggle(product.id)
        if savesFavorites {
            UserDefaults.standard.set(Array(favoriteIDs), forKey: favoritesKey)
        }
    }

    func selectCategory(_ category: String) {
        selectedCategory = category
        resetUnknownCategory()
    }

    /// Загружает каталог один раз. Повторные вызовы ничего не делают.
    func loadIfNeeded() {
        guard case .notLoaded = state else { return }
        load()
    }

    /// Вызывается при первой загрузке и по кнопке Try Again.
    func load() {
        state = .loading
        Task { // Загрузка идёт в фоне, приложение продолжает реагировать на нажатия.
            do {
                state = .loaded(try await CatalogClient.forApp().fetch())
                resetUnknownCategory()
            } catch is URLError {
                state = .failed("Check your internet connection and try again.")
            } catch {
                state = .failed("The product list is unavailable. Please try again.")
            }
        }
    }

    /// Если выбранной категории нет в каталоге, показываем все товары.
    private func resetUnknownCategory() {
        guard case .loaded(let catalog) = state else { return }
        if !catalog.categories.contains(selectedCategory) {
            selectedCategory = Catalog.allCategory
        }
    }
}
