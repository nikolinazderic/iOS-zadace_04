import SwiftUI

struct ArticleDetailView: View {
    let article: Article
    @Environment(NewsStorage.self) private var storageService
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                AsyncImage(url: article.imageURL) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Rectangle()
                        .foregroundStyle(.secondary.opacity(0.3))
                }
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .padding(10)
                .clipped()
                .frame(maxWidth: .infinity)
                CategoryBadge(category:article.category)
                    .padding(.leading, 15)
                Text(article.title)
                    .font(.largeTitle)
                    .bold()
                    .padding([.leading, .trailing], 10)
                HStack {
                    Text("Autor: \(article.author ?? "Nepoznat autor")")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding([.leading, .trailing], 10)
                    Spacer()
                    Text(article.publishedAt.formatted(date: .long, time: .omitted))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding([.leading, .trailing], 10)
                }
                Text(article.content)
                    .font(.body)
                    .padding([.leading, .trailing], 10)
            }
            .padding(.horizontal)
        }.onAppear {
            storageService.markAsRead(articleID: article.id)
        }
    }
}
