import SwiftUI

struct ArtworkDetailView: View {
    let artwork: Artwork

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                imageSection
                titleBlock
                    .padding(.horizontal, 20)
                    .padding(.top, 24)

                Divider()
                    .padding(.horizontal, 20)
                    .padding(.top, 20)

                metadataSection
                    .padding(.horizontal, 20)
                    .padding(.top, 20)

                if let descriptionText = strippedDescription {
                    Divider()
                        .padding(.horizontal, 20)
                        .padding(.top, 20)

                    Text(descriptionText)
                        .font(.body)
                        .foregroundStyle(.primary)
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                }

                if let visualDesc = artwork.attributes.aiAltText ?? artwork.attributes.altText {
                    Divider()
                        .padding(.horizontal, 20)
                        .padding(.top, 20)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("VISUAL DESCRIPTION")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .tracking(1.5)
                            .foregroundStyle(.secondary)

                        Text(visualDesc)
                            .font(.body)
                            .foregroundStyle(.primary)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }

                Spacer(minLength: 60)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemBackground))
    }

    // MARK: - Image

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
                        .frame(maxWidth: .infinity)
                case .failure:
                    EmptyView()
                case .empty:
                    Rectangle()
                        .fill(Color(.systemGray6))
                        .frame(maxWidth: .infinity, minHeight: 250)
                        .overlay { ProgressView() }
                @unknown default:
                    EmptyView()
                }
            }
        }
    }

    // MARK: - Title Block

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let artist = artwork.attributes.displayArtistText {
                Text(artist)
                    .font(.headline)
                    .fontWeight(.bold)
            }

            Text(artwork.attributes.title)
                .font(.title3)
                .italic()

            if let date = artwork.attributes.displayDate {
                Text(date)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Metadata

    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let medium = artwork.attributes.medium {
                metadataRow(label: "MEDIUM", value: medium)
            }
            if let dimensions = artwork.attributes.dimensions {
                metadataRow(label: "DIMENSIONS", value: dimensions)
            }
            if let classification = artwork.attributes.classification {
                metadataRow(label: "CLASSIFICATION", value: classification)
            }
            if let accession = artwork.attributes.accessionNumber {
                metadataRow(label: "ACCESSION NUMBER", value: accession)
            }
            if let credit = artwork.attributes.creditLine {
                metadataRow(label: "CREDIT", value: credit)
            }
            if let onView = artwork.attributes.onView {
                metadataRow(label: "ON VIEW", value: onView ? "Yes" : "No")
            }
        }
    }

    private func metadataRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .fontWeight(.semibold)
                .tracking(1.5)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
                .foregroundStyle(.primary)
        }
    }

    // MARK: - HTML Stripping

    private var strippedDescription: String? {
        guard let html = artwork.attributes.description, !html.isEmpty else {
            return nil
        }

        // Try NSAttributedString first
        if let data = html.data(using: .utf8),
           let attributed = try? NSAttributedString(
               data: data,
               options: [
                   .documentType: NSAttributedString.DocumentType.html,
                   .characterEncoding: String.Encoding.utf8.rawValue
               ],
               documentAttributes: nil
           ) {
            let text = attributed.string.trimmingCharacters(in: .whitespacesAndNewlines)
            return text.isEmpty ? nil : text
        }

        // Regex fallback
        let stripped = html
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return stripped.isEmpty ? nil : stripped
    }
}
