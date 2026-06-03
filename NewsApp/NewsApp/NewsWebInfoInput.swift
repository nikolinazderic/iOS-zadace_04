import Foundation

struct NewsDataResponse: Decodable {
    let results: [NewsData]
}

struct NewsData: Decodable {
    let article_id: String
    let title: String
    let description: String?
    let image_url: String?
    let creator: [String]?
    let pubDate: String?
    let category: [String]?
    
    enum CodingKeys: String, CodingKey {
            case article_id, title, description, image_url, creator, pubDate, category
        }
    
    func toDomain() -> Article {
        var resultsCategory: Category = .unknown
                
                if let prvaAPIKategorija = self.category?.first {
                    switch prvaAPIKategorija {
                    case "technology":
                        resultsCategory = .tech
                    case "sports":
                        resultsCategory = .sport(subcategory: .nogomet)
                    case "politics":
                        resultsCategory = .politics
                    case "science":
                        resultsCategory = .science
                    case "lifestyle", "entertainment":
                        resultsCategory = .lifestyle
                    case "top":
                        resultsCategory = .top
                    case "world":
                        resultsCategory = .world
                    default:
                        resultsCategory = .unknown
                    }
                }
        return Article(
                    id: self.article_id,
                    title: self.title,
                    content: self.description ?? "Nema sadržaja.",
                    imageURL: URL(string: self.image_url ?? "") ?? URL(string: "https://images.unsplash.com/photo-1504711434969-e33886168f5c")!,
                    publishedAt: Date(),
                    author: self.creator?.first ?? "Nepoznat autor",
                    category: resultsCategory
                )
    }
}

enum NetworkError: Error {
    case other(Error)
    case invalidResponse
    case unsuccessfulStatus(Int)
}

enum LoadingState<T> {
    case idle
    case loading
    case success(T)
    case failure(Error)
}

struct NewsWebInfoInput {
    private static let apiKey = "pub_27037406a44a483fab46a1723734574d"
    
    static func fetchNews() async throws -> [NewsData] {
        let urlString = "https://newsdata.io/api/1/latest?apikey=\(apiKey)&language=hr"
        
        let (data, response) = try await URLSession.shared.data(from: URL(string:urlString)!)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        guard 200...299 ~= httpResponse.statusCode else {
            throw NetworkError.unsuccessfulStatus(httpResponse.statusCode)
        }
        
        let decoded = try JSONDecoder().decode(NewsDataResponse.self, from: data)
        return decoded.results
    }
}
