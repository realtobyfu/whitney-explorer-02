import Foundation


// TODO: Use protocols here so we can mock the service layer for testing
protocol ArtworkServiceProtocol: Sendable {
    func fetchArtworks(page: Int, sort: ArtworkSort) async throws -> ArtworksResponse
    func searchArtworks(query: String, page: Int, sort: ArtworkSort) async throws -> ArtworksResponse
}

enum ArtworkSort: String, CaseIterable, Identifiable, Sendable {
    case defaultSort = ""
    case titleAsc = "title asc"
    case titleDesc = "title desc"
    case dateAsc = "sort_date asc"
    case dateDesc = "sort_date desc"
    case random = "random"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .defaultSort: "Default"
        case .titleAsc: "Title A–Z"
        case .titleDesc: "Title Z–A"
        case .dateAsc: "Date Ascending"
        case .dateDesc: "Date Descending"
        case .random: "Random"
        }
    }
}

struct ArtworkService: ArtworkServiceProtocol, Sendable {
    static let baseURL = "https://whitney.org/api"

    private static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }

    func fetchArtworks(page: Int = 1, sort: ArtworkSort = .defaultSort) async throws -> ArtworksResponse {
        var items: [URLQueryItem] = [
            URLQueryItem(name: "page", value: String(page))
        ]
        if sort != .defaultSort {
            items.append(URLQueryItem(name: "q[s]", value: sort.rawValue))
        }
        return try await request(queryItems: items)
    }

    func searchArtworks(query: String, page: Int = 1, sort: ArtworkSort = .defaultSort) async throws -> ArtworksResponse {
        var items: [URLQueryItem] = [
            URLQueryItem(name: "q[title_cont]", value: query),
            URLQueryItem(name: "page", value: String(page))
        ]
        if sort != .defaultSort {
            items.append(URLQueryItem(name: "q[s]", value: sort.rawValue))
        }
        return try await request(queryItems: items)
    }

    private func request(queryItems: [URLQueryItem]) async throws -> ArtworksResponse {
        guard var components = URLComponents(string: "\(Self.baseURL)/artworks") else {
            throw URLError(.badURL)
        }
        components.queryItems = queryItems
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        let (data, _) = try await URLSession.shared.data(from: url)
        return try Self.makeDecoder().decode(ArtworksResponse.self, from: data)
    }
}
