import SwiftUI

public struct ContentView: View {
    @State private var viewModel = ArtworksViewModel()
    @State private var activeTask: Task<Void, Never>?

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    searchBar
                    worksCount
                    artworkGrid
                }
            }
            .background(Color(.systemBackground))
            .navigationBarHidden(true)
            .navigationDestination(for: Artwork.self) { artwork in
                ArtworkDetailView(artwork: artwork)
            }
        }
        .task {
            await viewModel.loadInitial()
        }
    }

    private var header: some View {
        Text("COLLECTION")
            .font(.system(size: 38, weight: .black))
            .tracking(1)
            .padding(.horizontal, 16)
            .padding(.top, 20)
            .padding(.bottom, 12)
    }

    private var searchBar: some View {
        HStack(spacing: 0) {
            TextField("Search artists or works", text: $viewModel.searchText)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .onSubmit {
                    activeTask?.cancel()
                    activeTask = Task { await viewModel.search() }
                }

            Button {
                activeTask?.cancel()
                activeTask = Task { await viewModel.search() }
            } label: {
                Text("GO")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .frame(maxHeight: .infinity)
                    .background(.black)
            }
        }
        .frame(height: 40)
        .overlay {
            RoundedRectangle(cornerRadius: 0)
                .stroke(Color(.systemGray4), lineWidth: 1)
        }
        .padding(.horizontal, 16)
    }

    private var worksCount: some View {
        HStack {
            if viewModel.totalCount > 0 {
                Text("\(viewModel.totalCount.formatted()) works")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            sortMenu
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    private var sortMenu: some View {
        Menu {
            ForEach(ArtworkSort.allCases) { option in
                Button {
                    activeTask?.cancel()
                    activeTask = Task { await viewModel.applySort(option) }
                } label: {
                    if option == viewModel.sort {
                        Label(option.label, systemImage: "checkmark")
                    } else {
                        Text(option.label)
                    }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Text("SORT")
                    .font(.caption)
                    .fontWeight(.bold)
                    .tracking(1)
                Image(systemName: "chevron.down")
                    .font(.caption2)
            }
            .foregroundStyle(.primary)
        }
    }

    private var artworkGrid: some View {
        Group {
            if let error = viewModel.errorMessage {
                VStack(spacing: 12) {
                    Text("Unable to load artworks")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Retry") {
                        Task { await viewModel.loadInitial() }
                    }
                    .font(.caption)
                    .fontWeight(.bold)
                    .textCase(.uppercase)
                }
                .padding(.top, 60)
                .frame(maxWidth: .infinity)
            } else if viewModel.isLoading {
                ProgressView()
                    .padding(.vertical, 60)
                    .frame(maxWidth: .infinity)
            } else {
                LazyVGrid(columns: columns, spacing: 24) {
                    ForEach(viewModel.artworks) { artwork in
                        NavigationLink(value: artwork) {
                            ArtworkGridItem(artwork: artwork)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)

                paginationControls
            }
        }
    }

    private var paginationControls: some View {
        HStack(spacing: 0) {
            Spacer()

            Button {
                activeTask?.cancel()
                activeTask = Task { await viewModel.previousPage() }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .bold))
                    .frame(width: 44, height: 44)
                    .foregroundStyle(viewModel.hasPreviousPage ? .primary : .quaternary)
            }
            .disabled(!viewModel.hasPreviousPage)

            pageButtons

            Button {
                activeTask?.cancel()
                activeTask = Task { await viewModel.nextPage() }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .frame(width: 44, height: 44)
                    .foregroundStyle(viewModel.hasNextPage ? .primary : .quaternary)
            }
            .disabled(!viewModel.hasNextPage)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 40)
    }

    private var pageButtons: some View {
        let pages = computeVisiblePages()
        return HStack(spacing: 0) {
            ForEach(pages, id: \.self) { page in
                if page == -1 {
                    Text("–")
                        .font(.subheadline)
                        .frame(width: 44, height: 44)
                        .foregroundStyle(.secondary)
                } else {
                    Button {
                        activeTask?.cancel()
                        activeTask = Task { await viewModel.goToPage(page) }
                    } label: {
                        Text("\(page)")
                            .font(.subheadline)
                            .fontWeight(page == viewModel.currentPage ? .bold : .regular)
                            .frame(width: 44, height: 44)
                            .foregroundStyle(page == viewModel.currentPage ? .white : .primary)
                            .background(page == viewModel.currentPage ? Color.black : Color.clear)
                    }
                }
            }
        }
    }

    private func computeVisiblePages() -> [Int] {
        let current = viewModel.currentPage
        let total = viewModel.totalPages

        guard total > 1 else { return [1] }

        var pages: [Int] = []

        // Always show first page
        pages.append(1)

        // Show ellipsis and pages around current
        if current > 3 {
            pages.append(-1) // ellipsis marker
        }

        // Pages around current
        let rangeStart = max(2, current - 1)
        let rangeEnd = min(total - 1, current + 1)

        for p in rangeStart...rangeEnd where p > 1 && p < total {
            pages.append(p)
        }

        // Show ellipsis before last page
        if current < total - 2 {
            pages.append(-1) // ellipsis marker
        }

        // Always show last page
        if total > 1 {
            pages.append(total)
        }

        return pages
    }
}
