import SwiftUI

// Небольшие элементы, которые используются на нескольких экранах.

enum Palette {
    static let ink = Color(white: 0.07)
    static let secondary = Color(white: 0.42)
    static let surface = Color(white: 0.96)
    static let badge = Color(red: 0.70, green: 0.22, blue: 0.08)
}

/// Логотип Nike. Цвет берёт у родителя, размер задаётся снаружи через frame.
struct BrandMark: View {
    var body: some View {
        Image("Swoosh")
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .accessibilityLabel("Nike")
    }
}

/// Фото из ресурсов приложения. Заполняет отведённое место, лишнее обрезается.
struct LocalPhoto: View {
    let name: String

    var body: some View {
        Color.clear
            .overlay {
                Image(decorative: name)
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
            .contentShape(Rectangle())
    }
}

/// Кнопка-капсула: белая или прозрачная с белым контуром.
struct PillStyle: ButtonStyle {
    var outlined = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(outlined ? Color.white : Palette.ink)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(outlined ? Color.clear : .white, in: Capsule())
            .overlay { Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1) }
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Ряд надписей с линией под выбранной. Используется для Men / Women / Kids и для категорий.
/// @Binding означает, что выбранное значение хранит родительский экран, а здесь его можно менять.
struct UnderlinedPicker: View {
    let options: [String]
    @Binding var selection: String
    @Namespace private var animation
    // Настройка iPhone «Уменьшение движения».
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(options, id: \.self) { option in
                        optionButton(option)
                    }
                }
                .padding(.horizontal, 6)
            }
            // Выбранная надпись всегда прокручивается в видимую область.
            .onAppear { scroll.scrollTo(selection) }
            .onChange(of: selection) { newValue in
                withAnimation(reduceMotion ? nil : .default) { scroll.scrollTo(newValue) }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .animation(.easeInOut(duration: 0.25), value: selection)
    }

    private func optionButton(_ option: String) -> some View {
        let isSelected = option == selection
        return Button {
            selection = option
        } label: {
            Text(option)
                .font(.body.weight(.medium))
                .foregroundStyle(isSelected ? Palette.ink : Palette.secondary)
                .frame(minHeight: 50)
                .overlay(alignment: .bottom) {
                    if isSelected {
                        // Общий id связывает линии: старая плавно переезжает на место новой.
                        // Если движение уменьшено, id разные и линия не ездит.
                        Rectangle()
                            .fill(Palette.ink)
                            .frame(height: 2.5)
                            .matchedGeometryEffect(id: reduceMotion ? option : "line", in: animation)
                    }
                }
                .padding(.horizontal, 12)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .id(option)
    }
}
