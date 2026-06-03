import SwiftUI

struct ContentView: View {
    @Environment(NewsStorage.self) private var storageService
    @State private var loadingState: LoadingState<[Article]> = .idle
    @State private var selectedTab = 0
    
    var body: some View {
        TabView (selection: $selectedTab) {
            NavigationStack {
                Group{
                    switch loadingState {
                    case .idle:
                        Color.clear
                    case .loading:
                        VStack(spacing: 22){
                            ProgressView().scaleEffect(1)
                        }
                    case .success(let articles):
                        ScrollView {
                            VStack(spacing: 16) {
                                ForEach(articles) { article in
                                    NavigationLink(value: article) {
                                        ArticleView(article: article, isRead: storageService.readArticlesID.contains(article.id))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding()
                        }.id(storageService.readArticlesID.count)
                    case .failure(let error):
                        VStack(spacing: 22){
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.largeTitle)
                                .foregroundStyle(Color.red)
                            Text("Loading failed...")
                                .font(.headline)
                            Text(error.localizedDescription)
                                .foregroundStyle(.secondary)
                                .font(.subheadline)
                                .multilineTextAlignment(.center)
                                .padding()
                            Button("Try again"){
                                Task {
                                    await loadArticles()
                                }
                            }.buttonStyle(.borderedProminent)
                        }
                    }
                }
                .navigationTitle("Vijesti")
                .navigationDestination(for: Article.self) { article in
                    ArticleDetailView(article: article)
                        .onAppear {
                            print("marking as read: \(article.id)")
                            storageService.markAsRead(articleID: article.id)
                            print("readArticlesID now: \(storageService.readArticlesID)")
                        }
                }
                .task {
                    await loadArticles()
                }
            }
            .tabItem {
                Label("Vijesti", systemImage: "newspaper")
            }
            .tag(0)
    
            WordleView()
                .tabItem {
                    Label("Igrice", systemImage: "gamecontroller")
                }
                .tag(1)
            WeatherView()
                .tabItem {
                    Label("Vrijeme", systemImage: "cloud.sun.fill")
                }
                .tag(2)
        }
    }
    
    private func loadArticles() async {
        if !storageService.cachedArticles.isEmpty {
            loadingState = .success(storageService.cachedArticles)
        } else {
            loadingState = .loading
        }

        do {
            let justNews = try await NewsWebInfoInput.fetchNews()
            let mappedArticles = justNews.map{$0.toDomain()}
            storageService.saveArticlesToDisk(mappedArticles)
            loadingState = .success(mappedArticles)
        } catch {
            if storageService.cachedArticles.isEmpty {
                loadingState = .failure(error)
            } else {
                print("Greska pri cachiranju")
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(AuthService())
        .environment(NewsStorage())
}
