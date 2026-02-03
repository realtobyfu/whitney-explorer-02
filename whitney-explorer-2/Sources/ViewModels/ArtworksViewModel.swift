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
    private(set) var currentPage = 1

    private let service = ArtworkService()
    private var currentSearchQuery = ""
    private static let pageSize = 30

    var totalPages: Int {
        guard totalCount > 0 else { return 1 }
        return (totalCount + Self.pageSize - 1) / Self.pageSize
    }

    var hasPreviousPage: Bool { currentPage > 1 }
    var hasNextPage: Bool { currentPage < totalPages }

    func loadInitial() async {
        currentPage = 1
        artworks = []
        await fetchPage()
    }

    func search() async {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        currentSearchQuery = trimmed
        currentPage = 1
        artworks = []
        await fetchPage()
    }

    func applySort(_ newSort: ArtworkSort) async {
        sort = newSort
        currentPage = 1
        artworks = []
        await fetchPage()
    }

    func goToPage(_ page: Int) async {
        guard page >= 1, page <= totalPages, page != currentPage else { return }
        currentPage = page
        artworks = []
        await fetchPage()
    }

    func nextPage() async {
        guard hasNextPage else { return }
        await goToPage(currentPage + 1)
    }

    func previousPage() async {
        guard hasPreviousPage else { return }
        await goToPage(currentPage - 1)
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
            artworks = response.data
            totalCount = response.meta.total
        } catch {
            guard !Task.isCancelled else { return }
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
