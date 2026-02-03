import Foundation

struct ArtworksResponse: Decodable, Sendable {
    let data: [Artwork]
    let meta: ResponseMeta
    let links: PaginationLinks
}

struct ArtworkDetailResponse: Decodable, Sendable {
    let data: Artwork
}

struct ResponseMeta: Decodable, Sendable {
    let total: Int
}

struct PaginationLinks: Decodable, Sendable {
    let prev: String?
    let next: String?
    let first: String?
    let last: String?
}
