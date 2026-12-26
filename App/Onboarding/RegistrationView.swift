import SwiftUI

/// Форма регистрации для демонстрации. Введённые данные никуда не отправляются и не сохраняются.
struct RegistrationView: View {
    private enum Field { case email, code, firstName, lastName, password }

    @Environment(\.dismiss) private var dismiss // Закрывает форму.
    @FocusState private var focusedField: Field? // Поле, для которого открыта клавиатура.

    @State private var email = "john.mobbin@example.com"
    @State private var code = ""
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var password = ""
    @State private var showsPassword = false
    @State private var birthDate = Date.now

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    BrandMark()
                        .frame(width: 54)

                    Text("Now let’s make you a Nike Member.")
                        .font(.title.weight(.semibold))
                        .tracking(-0.6)
                        .accessibilityAddTraits(.isHeader)

                    emailRow
                    codeField
                    nameFields
                    passwordSection
                    birthDateSection

                    Text("Demo only. No code is sent and no details are saved.")
                        .font(.footnote)
                        .foregroundStyle(Palette.secondary)
                }
                .padding(.horizontal, 26)
                .padding(.vertical, 30)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Join Us")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: cancel)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focusedField = nil }
                }
            }
        }
        .tint(Palette.ink)
    }

    private func cancel() {
        password = "" // Иначе iOS предложит сохранить введённый пароль.
        focusedField = nil // Скрывает клавиатуру.
        dismiss()
    }

    private var emailRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Enter the code for")
            HStack {
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .foregroundStyle(Palette.secondary)
                    .focused($focusedField, equals: .email)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .code }
                Button { focusedField = .email } label: { Text("Edit").underline() }
            }
        }
    }

    private var codeField: some View {
        HStack {
            TextField("Code", text: $code)
                .keyboardType(.numberPad)
                .focused($focusedField, equals: .code)
            Button { code = "" } label: { Image(systemName: "arrow.clockwise") }
                .accessibilityLabel("Clear code")
        }
        .outlinedField("Code")
    }

    private var nameFields: some View {
        HStack(spacing: 12) {
            TextField("First Name", text: $firstName)
                .focused($focusedField, equals: .firstName)
                .submitLabel(.next)
                .onSubmit { focusedField = .lastName }
                .outlinedField("First Name")
            TextField("Last Name", text: $lastName)
                .focused($focusedField, equals: .lastName)
                .submitLabel(.next)
                .onSubmit { focusedField = .password }
                .outlinedField("Last Name")
        }
    }

    private var passwordSection: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Group {
                    if showsPassword {
                        TextField("Password", text: $password)
                    } else {
                        SecureField("Password", text: $password) // Показывает точки вместо букв.
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focusedField, equals: .password)

                Button {
                    showsPassword.toggle()
                } label: {
                    Image(systemName: showsPassword ? "eye.slash" : "eye")
                        .frame(width: 36, height: 44)
                }
                .accessibilityLabel(showsPassword ? "Hide password" : "Show password")
            }
            .outlinedField("Password")

            hint("Minimum of 8 characters", isMet: password.count >= 8)
            hint("Uppercase, lowercase and one number", isMet: hasRequiredCharacters)
        }
    }

    private var hasRequiredCharacters: Bool {
        password.contains { $0.isUppercase }
            && password.contains { $0.isLowercase }
            && password.contains { $0.isNumber }
    }

    /// Подсказка под паролем. Когда условие выполнено, она становится зелёной.
    private func hint(_ text: String, isMet: Bool) -> some View {
        Label(text, systemImage: isMet ? "checkmark.circle.fill" : "circle")
            .font(.footnote)
            .foregroundStyle(isMet ? Color.green : Palette.secondary)
    }

    private var birthDateSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            // «...Date.now» запрещает выбрать дату в будущем.
            DatePicker(selection: $birthDate, in: ...Date.now, displayedComponents: .date) {
                Label("Date of Birth", systemImage: "calendar")
            }
            .datePickerStyle(.compact)
            .padding(.horizontal, 12)
            .frame(minHeight: 56)
            .overlay { RoundedRectangle(cornerRadius: 8).stroke(.gray) }

            Text("Get a Nike Member Reward on your birthday.")
                .font(.footnote)
                .foregroundStyle(Palette.secondary)
        }
    }
}

private extension View {
    /// Рамка вокруг поля с маленькой подписью на верхней линии.
    func outlinedField(_ name: String) -> some View {
        padding(.horizontal, 13)
            .frame(maxWidth: .infinity, minHeight: 56)
            .overlay { RoundedRectangle(cornerRadius: 8).stroke(.gray) }
            .overlay(alignment: .topLeading) {
                Text(name)
                    .font(.caption)
                    .padding(.horizontal, 4)
                    .background(.white)
                    .foregroundStyle(Palette.secondary)
                    .offset(x: 10, y: -8)
                    .accessibilityHidden(true)
            }
    }
}
