import SwiftUI

/// Заставка и приветствие. Сначала на чёрном фоне виден только логотип.
/// Затем он плавно переезжает к тексту, а фото и кнопки проявляются.
struct WelcomeView: View {
    let onSignIn: () -> Void

    // Место логотипа: по центру экрана или над текстом.
    private enum LogoPlace { case center, aboveText }

    @State private var isRevealed = false
    @State private var showsRegistration = false
    @Namespace private var logoPlaces

    var body: some View {
        GeometryReader { screen in
            let height = screen.size.height
            ZStack {
                Color.black
                photo(height: height * 0.62)
                    .opacity(isRevealed ? 1 : 0)

                logoPlaceholder(.center, width: 128)

                VStack(alignment: .leading, spacing: 0) {
                    Spacer(minLength: 0)
                    logoPlaceholder(.aboveText, width: 76)
                        .padding(.bottom, height * 0.045)
                    textAndButtons(screen: screen.size)
                        .opacity(isRevealed ? 1 : 0)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, max(screen.safeAreaInsets.bottom + 22, height * 0.12))
                .allowsHitTesting(isRevealed)
                .accessibilityHidden(!isRevealed)

                // Логотип один. Он занимает место, id которого сейчас выбран.
                BrandMark()
                    .matchedGeometryEffect(id: isRevealed ? LogoPlace.aboveText : .center,
                                           in: logoPlaces, isSource: false)
            }
            .foregroundStyle(.white)
        }
        .ignoresSafeArea()
        .task {
            // Заставка видна 0,6 секунды, затем начинается анимация.
            try? await Task.sleep(nanoseconds: 600_000_000)
            withAnimation(.easeInOut(duration: 0.85)) { isRevealed = true }
        }
        .sheet(isPresented: $showsRegistration) { RegistrationView() }
    }

    /// Невидимый прямоугольник, который отмечает место для логотипа.
    private func logoPlaceholder(_ place: LogoPlace, width: CGFloat) -> some View {
        Color.clear
            .frame(width: width, height: width * 0.35)
            .matchedGeometryEffect(id: place, in: logoPlaces)
    }

    private func textAndButtons(screen: CGSize) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Nike App\nBringing Nike Members\nthe best products,\ninspiration and stories\nin sport.")
                .font(.system(size: min(32, screen.width * 0.076), weight: .semibold))
                .tracking(-0.65)
                .lineSpacing(0.5)
                .lineLimit(5)
                .minimumScaleFactor(0.86)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, screen.height * 0.04)

            HStack(spacing: 12) {
                Button("Join Us") { showsRegistration = true }
                    .buttonStyle(PillStyle())
                Button("Sign In", action: onSignIn)
                    .buttonStyle(PillStyle(outlined: true))
            }
        }
    }

    /// Фото в верхней части экрана. Градиент плавно переводит его в чёрный фон.
    private func photo(height: CGFloat) -> some View {
        VStack(spacing: 0) {
            LocalPhoto(name: "Welcome")
                .frame(height: height)
                .overlay {
                    LinearGradient(
                        stops: [
                            .init(color: .black.opacity(0.05), location: 0),
                            .init(color: .clear, location: 0.6),
                            .init(color: .black.opacity(0.28), location: 0.84),
                            .init(color: .black, location: 1)
                        ],
                        startPoint: .top, endPoint: .bottom
                    )
                }
            Spacer(minLength: 0)
        }
        .accessibilityHidden(true)
    }
}
