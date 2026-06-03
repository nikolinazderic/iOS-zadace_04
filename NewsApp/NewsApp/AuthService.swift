import Foundation
import Observation

struct LoginRequest: Encodable {
    let username: String
    let password: String
}

struct LoginResponse: Decodable {
    let token: String
    let username: String
}

@Observable
final class AuthService: Sendable {
    var token: String? = nil
    var username: String? = nil
    var isAuthenticated: Bool {
        return token != nil
    }
    
    func logout() {
        token = nil
        username = nil
    }
    
    func login(username: String, password: String) async throws {
        let urlString = "https://ios-vjestina.flabbergast.com/login"
        let url = URL(string: urlString)!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let loginInfo = LoginRequest(username: username, password: password)
        request.httpBody = try? JSONEncoder().encode(loginInfo)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
            }
                
        guard 200...299 ~= httpResponse.statusCode else {
            throw NetworkError.unsuccessfulStatus(httpResponse.statusCode)
            }
        
        let loginResponse = try JSONDecoder().decode(LoginResponse.self, from: data)
        self.token = loginResponse.token
        self.username = loginResponse.username
    }
}
