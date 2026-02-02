import Foundation

struct ArtworksResponse: Decodable {
    let data: [Artwork]
    let meta: ResponseMeta
    let links: PaginationLinks
}

struct ArtworkDetailResponse: Decodable {
    let data: Artwork
}

struct ResponseMeta: Decodable {
    let total: Int
}

struct PaginationLinks: Decodable {
    let prev: String?
    let next: String?
    let first: String?
    let last: String?
}
