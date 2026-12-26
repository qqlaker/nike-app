import SwiftUI

// Отсюда запускается приложение.
@main
struct NikeCatalogApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.light)
        }
    }
}

// Показывает один из четырёх этапов: приветствие → коллаж → интересы → магазин.
// Когда меняется stage, SwiftUI сам перерисовывает экран.
private struct RootView: View {
    private enum Stage { case welcome, collage, interests, store }

    @State private var stage = Stage.welcome
    // Настройка iPhone «Уменьшение движения».
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            switch stage {
            case .welcome:
                WelcomeView(onSignIn: { stage = .collage })
            case .collage:
                CollageView(onStart: { stage = .interests })
            case .interests:
                InterestsView(onNext: { stage = .store })
            case .store:
                StoreTabs()
            }
        }
        // Чёрный фон лежит под ZStack. Внутри ZStack он закрывал бы исчезающий экран.
        .background { Color.black.ignoresSafeArea() }
        // Старый экран плавно исчезает, новый проявляется.
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: stage)
        .statusBarHidden(stage != .store)
        // Если движение уменьшено, отключаются и анимации, запущенные через withAnimation.
        .transaction { if reduceMotion { $0.animation = nil } }
    }
}
