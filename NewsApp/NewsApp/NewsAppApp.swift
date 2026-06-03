import SwiftUI

@main
struct NewsAppApp: App {
    @State private var authService = AuthService()
    @State private var storageService = NewsStorage()
    var body: some Scene {
        WindowGroup {
            if authService.isAuthenticated {
                ContentView()
                    .environment(authService)
                    .environment(storageService)
            } else {
                LoginView().environment(authService)
            }
        }
    }
}
