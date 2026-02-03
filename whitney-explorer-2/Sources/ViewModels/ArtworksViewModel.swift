import Foundation
import Observation

@Observable
@MainActor
final class ArtworksViewModel {
    var artworks: [Artwork] = []
    var searchText = ""
    var isLoading = false
    var errorMessage: String?
    var totalCount: Int = 0
    var sort: ArtworkSort = .defaultSort

    private let service = ArtworkService()
    private var currentPage = 1
    private var hasMorePages = true
    private var currentSearchQuery = ""

    func loadInitial() async {
        currentPage = 1
        hasMorePages = true
        artworks = []
        await fetchPage()
    }

    func search() async {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        currentSearchQuery = trimmed
        currentPage = 1
        hasMorePages = true
        artworks = []
        await fetchPage()
    }

    func applySort(_ newSort: ArtworkSort) async {
        sort = newSort
        currentPage = 1
        hasMorePages = true
        artworks = []
        await fetchPage()
    }

    func loadMoreIfNeeded(currentItem: Artwork) async {
        guard let last = artworks.last, last.id == currentItem.id else { return }
        guard hasMorePages, !isLoading else { return }
        currentPage += 1
        await fetchPage()
    }

    private func fetchPage() async {
        isLoading = true
        errorMessage = nil

        do {
            let response: ArtworksResponse
            if currentSearchQuery.isEmpty {
                response = try await service.fetchArtworks(page: currentPage, sort: sort)
            } else {
                response = try await service.searchArtworks(query: currentSearchQuery, page: currentPage, sort: sort)
            }
            guard !Task.isCancelled else { return }
            artworks.append(contentsOf: response.data)
            totalCount = response.meta.total
            hasMorePages = response.links.next != nil
        } catch {
            guard !Task.isCancelled else { return }
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
