import Foundation
import Observation

@Observable
final class NewsStorage: @unchecked Sendable {
    var readArticlesID: Set<String> = []
    var cachedArticles: [Article] = []
    
    private let userDefaultsKey = "readArticles"
    
    private var cacheFileURL: URL {
            let fileManager = FileManager.default
            let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
            return documentsDirectory.appendingPathComponent("news_cache.json")
        }
    
    init() {
        loadReadArticles()
        loadArticlesFromDisk()
    }
    
    func markAsRead(articleID: String) {
        readArticlesID.insert(articleID)
        saveReadArticles()
    }
    
    private func saveReadArticles() {
        do {
            let arrayFromSet = Array(readArticlesID)
            let data = try JSONEncoder().encode(arrayFromSet)
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
            print("sve je dobro spremljeno u userDefaults")
        } catch {
            print("greška u spremanju u userDefaults")
        }
    }
    
    private func loadReadArticles() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey) else {
            self.readArticlesID = []
            return
        }
        
        do {
            let decodedArray = try JSONDecoder().decode([String].self, from: data)
            self.readArticlesID = Set(decodedArray)
            print("uspešno učitano iz userDefaults")
        } catch {
            print("greška u učitavanju iz userDefaults")
            return
        }
    }
    
    func saveArticlesToDisk(_ articles: [Article]) {
        self.cachedArticles = articles
        do {
            let data = try JSONEncoder().encode(articles)
            try data.write(to: cacheFileURL, options: .atomic)
            print("sve je dobro spremljeno na disk")
        } catch {
            print("greška u spremanju na disk")
        }
    }
    
    private func loadArticlesFromDisk() {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: cacheFileURL.path) else {
            print("Cache datoteka je nepostojeca")
            self.cachedArticles = []
            return
        }
        
        do {
            let data = try Data(contentsOf: cacheFileURL)
            let decodedArticles = try JSONDecoder().decode([Article].self, from: data)
            self.cachedArticles = decodedArticles
            print("Uspjesno ucitano s diska")
        } catch {
            print("Greška pri citanju sa diska")
            self.cachedArticles = []
        }
    }
}
