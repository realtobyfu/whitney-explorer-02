import SwiftUI

struct ArtworkGridItem: View {
    let artwork: Artwork

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            imageSection
            textSection
        }
    }

    @ViewBuilder
    private var imageSection: some View {
        if let imageURL = artwork.attributes.images?.first?.url,
           let url = URL(string: imageURL) {
            CachedAsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity, minHeight: 120, maxHeight: 260)
                        .clipped()
                case .failure:
                    placeholderView
                case .empty:
                    Rectangle()
                        .fill(Color(.systemGray6))
                        .frame(maxWidth: .infinity, minHeight: 120, maxHeight: 260)
                        .overlay {
                            ProgressView()
                        }
                @unknown default:
                    placeholderView
                }
            }
        } else {
            placeholderView
        }
    }

    private var placeholderView: some View {
        Rectangle()
            .fill(Color(.systemGray5))
            .frame(minHeight: 140, maxHeight: 200)
            .overlay {
                Text("No Image")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(1)
            }
    }

    private var textSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let artist = artwork.attributes.displayArtistText {
                Text(artist)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
            }

            Text(artwork.attributes.title)
                .font(.caption)
                .italic()
                .foregroundStyle(.primary)
                .lineLimit(2)

            if let date = artwork.attributes.displayDate {
                Text(date)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
