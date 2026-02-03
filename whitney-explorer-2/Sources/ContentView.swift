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
            } else {
                LazyVGrid(columns: columns, spacing: 24) {
                    ForEach(viewModel.artworks) { artwork in
                        NavigationLink(value: artwork) {
                            ArtworkGridItem(artwork: artwork)
                        }
                        .buttonStyle(.plain)
                        .task {
                            await viewModel.loadMoreIfNeeded(currentItem: artwork)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 40)

                if viewModel.isLoading {
                    ProgressView()
                        .padding(.vertical, 24)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }
}
