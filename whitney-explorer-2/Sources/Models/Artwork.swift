import Foundation

struct Artwork: Identifiable, Decodable, Hashable, Sendable {
    let id: String
    let type: String
    let attributes: ArtworkAttributes
    let relationships: ArtworkRelationships?
}

struct ArtworkAttributes: Decodable, Hashable, Sendable {
    let id: Int
    let tmsId: Int
    let title: String
    let displayDate: String?
    let accessionNumber: String?
    let dimensions: String?
    let medium: String?
    let department: String?
    let classification: String?
    let creditLine: String?
    let isVirtual: Bool?
    let isPortfolio: Bool?
    let edition: String?
    let description: String?
    let aiAltText: String?
    let altText: String?
    let onView: Bool?
    let displayArtistText: String?
    let images: [ArtworkImage]?
}

struct ArtworkImage: Identifiable, Decodable, Hashable, Sendable {
    let id: Int
    let url: String
}

struct ArtworkRelationships: Decodable, Hashable, Sendable {
    let artists: RelationshipData?
}

struct RelationshipData: Decodable, Hashable, Sendable {
    let data: [RelationshipItem]
}

struct RelationshipItem: Identifiable, Decodable, Hashable, Sendable {
    let id: String
    let type: String
}
