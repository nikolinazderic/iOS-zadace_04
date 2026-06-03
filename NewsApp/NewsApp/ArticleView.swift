import SwiftUI

struct ArticleView: View {
    let article: Article
    var isRead: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 15) {

            AsyncImage(url: article.imageURL) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Rectangle()
                    .foregroundStyle(.secondary.opacity(0.3))
            }
            .frame(width: 120, height: 100)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 5) {
                HStack {
                        CategoryBadge(category: article.category)
                        if(!isRead) {
                            New()
                    }
                    }

                Text(article.title)
                    .font(.headline)
                    .foregroundStyle(article.titleColor)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)


                Text(article.content)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding(20)
        .background(Color(uiColor: .systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .shadow(color: .primary.opacity(0.1), radius: 16)
    }
}

struct CategoryBadge: View {
    let category: Category

    var body: some View {
        Text(category.displayName)
            .lineLimit(1)
            .font(.caption2)
            .fontWeight(.bold)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(category.color.opacity(0.35))
            .foregroundStyle(category.color)
            .clipShape(Capsule())
    }
}

struct New: View {
    var body: some View {
        Text("New")
            .font(.caption2)
            .fontWeight(.bold)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(Color(.red).opacity(0.35))
            .foregroundStyle(Color(.red))
            .clipShape(Capsule())
    }
}
