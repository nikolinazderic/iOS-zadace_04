import SwiftUI

struct LoginView: View {
    @Environment(AuthService.self) private var authService
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var isLoggingIn = false
    @FocusState private var keyboardActive: Bool
    var body: some View {
        VStack(spacing: 20) {
            Text("Login")
                .font(.largeTitle.bold())
                .padding()
            TextField("Username", text: $username)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .padding(10)
                .background(.gray.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 24)
                .focused($keyboardActive)
            SecureField("Password", text: $password)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .padding(10)
                .background(.gray.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 24)
                .focused($keyboardActive)
            Button(action: {
                Task {
                    keyboardActive = false
                    isLoggingIn = true
                    do {
                        try await authService.login(username: username, password: password)
                    } catch {
                        print("Login nije uspio: \(error)")
                    }
                    isLoggingIn = false
                }
            }) {if isLoggingIn {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text("Login")
                        }
                        }.font(.headline)
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.roundedRectangle(radius: 12))
            .padding(10)
        }
        .padding()
    }
}

#Preview {
    LoginView().environment(AuthService())
}
