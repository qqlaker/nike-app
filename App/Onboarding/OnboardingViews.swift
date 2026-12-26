import SwiftUI

/// Первый шаг онбординга: текст и кнопка поверх коллажа.
struct CollageView: View {
    let onStart: () -> Void

    var body: some View {
        GeometryReader { screen in
            VStack(alignment: .leading, spacing: 0) {
                StepIndicator(step: 1)
                Text("To personalize your experience and connect you to sport, we’ve got a few questions for you.")
                    .font(.system(size: min(34, screen.size.width * 0.082), weight: .semibold))
                    .tracking(-0.7)
                    .lineSpacing(3)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.leading, 24)
                    .padding(.trailing, 38)
                Spacer()
                Button("Get Started", action: onStart)
                    .buttonStyle(PillStyle())
                    .frame(width: 166)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 28)
            }
            .foregroundStyle(.white)
            .background { PhotoCollage().ignoresSafeArea() }
        }
    }
}

/// Коллаж из шести отдельных фотографий. Размеры заданы в долях экрана.
/// HStack ставит элементы в ряд, VStack — друг под другом.
private struct PhotoCollage: View {
    var body: some View {
        GeometryReader { screen in
            let width = screen.size.width
            let height = screen.size.height
            let gap = width * 0.028

            VStack(spacing: gap) {
                HStack(spacing: gap) {
                    tile("CityRun").frame(width: width * 0.4)
                    tile("RedShoes")
                }
                .frame(height: height * 0.48)

                HStack(alignment: .top, spacing: gap) {
                    tile("Stretch")
                        .frame(width: width * 0.4, height: height * 0.38)
                    VStack(spacing: gap) {
                        HStack(spacing: gap) {
                            tile("Locker")
                            tile("Gym").frame(width: width * 0.16)
                        }
                        .frame(height: height * 0.25)
                        tile("Sled")
                    }
                }
            }
            .offset(y: height * 0.024)
            .overlay { shade }
        }
        .background(.black)
        .clipped()
        .accessibilityHidden(true)
    }

    private func tile(_ name: String) -> some View {
        LocalPhoto(name: name)
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    /// Затемнение, на котором хорошо читается белый текст.
    private var shade: some View {
        LinearGradient(
            stops: [
                .init(color: .black, location: 0),
                .init(color: .black.opacity(0.94), location: 0.13),
                .init(color: .black.opacity(0.57), location: 0.38),
                .init(color: .black.opacity(0.35), location: 0.68),
                .init(color: .black.opacity(0.48), location: 0.85),
                .init(color: .black, location: 1)
            ],
            startPoint: .top, endPoint: .bottom
        )
    }
}

/// Второй шаг: список интересов. Можно выбрать сколько угодно строк или ни одной.
struct InterestsView: View {
    let onNext: () -> Void

    // Названия выбранных интересов. Они хранятся отдельно от строк, поэтому не теряются при прокрутке.
    @State private var selected: Set<String> = []

    private let interests: [(name: String, photo: String)] = [
        ("Air Max", "AirMax"),
        ("Baseball", "Baseball"),
        ("Big & Tall", "BigTall"),
        ("Cross-Training", "CrossTraining"),
        ("Dance", "Dance"),
        ("Lacrosse", "Lacrosse"),
        ("Maternity", "Maternity"),
        ("N7", "N7"),
        ("Nike Sportswear", "Sportswear"),
        ("Basketball", "Basketball"),
        ("Running", "Running"),
        ("Soccer", "Soccer"),
        ("Tennis", "Tennis"),
        ("Training", "Training")
    ]

    var body: some View {
        VStack(spacing: 0) {
            StepIndicator(step: 2)
            ScrollView {
                LazyVStack(spacing: 0) {
                    Text("What are you into?")
                        .font(.title.weight(.semibold))
                        .tracking(-0.6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 14)
                        .accessibilityAddTraits(.isHeader)

                    ForEach(interests, id: \.name) { interest in
                        row(name: interest.name, photo: interest.photo)
                        Divider().overlay(.white.opacity(0.18))
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 110) // Место под кнопкой Next.
            }
            .overlay(alignment: .bottom) { nextButton }
        }
        .foregroundStyle(.white)
        .background {
            LocalPhoto(name: "Welcome")
                .blur(radius: 42)
                .opacity(0.27)
                .ignoresSafeArea()
        }
    }

    private func row(name: String, photo: String) -> some View {
        let isSelected = selected.contains(name)
        return Button {
            withAnimation(.easeInOut(duration: 0.16)) { selected.toggle(name) }
        } label: {
            HStack(spacing: 18) {
                LocalPhoto(name: photo)
                    .frame(width: 62, height: 62)
                    .clipShape(Circle())
                Text(name)
                    .font(.title3.weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(.white.opacity(isSelected ? 1 : 0.8))
                Spacer(minLength: 0)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 28, weight: .light))
                    .foregroundStyle(.white.opacity(isSelected ? 1 : 0.5))
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 94)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var nextButton: some View {
        Button("Next", action: onNext)
            .buttonStyle(PillStyle())
            .frame(width: 138)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 26)
            .background {
                LinearGradient(colors: [.clear, .black.opacity(0.96)], startPoint: .top, endPoint: .bottom)
                    .allowsHitTesting(false)
            }
    }
}

/// Полоска этапа вверху экрана: заполнена наполовину или целиком.
private struct StepIndicator: View {
    let step: Int

    var body: some View {
        Capsule()
            .fill(.white.opacity(0.33))
            .frame(width: 168, height: 3)
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(.white)
                    .frame(width: step == 1 ? 84 : 168)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 18)
            .padding(.bottom, 32)
            .accessibilityElement()
            .accessibilityLabel("Step \(step) of 2")
    }
}
