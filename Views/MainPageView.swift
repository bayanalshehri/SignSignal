import SwiftUI

struct MainPageView: View {

    @StateObject private var viewModel = HomeViewModel()

    @State private var isShowingFilterSheet: Bool = false
    @State private var selectedSort: SortOption = .closest
    @State private var isFilteringFavorites: Bool = false
    @State private var isShowingLanguageSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("white").edgesIgnoringSafeArea(.all)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 15) {

                        HStack {
                            HStack {
                                Image(systemName: "magnifyingglass").foregroundColor(.gray)

                                TextField("Search", text: $viewModel.searchText)
                                    .submitLabel(.search)
                                    .onSubmit {
                                        Task {
                                            await viewModel.search()
                                        }
                                    }
                                    .foregroundColor(.gray)
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity)
                            .background(Color("gray").opacity(0.4))
                            .cornerRadius(50)

                            Button {
                                isShowingFilterSheet.toggle()
                            } label: {
                                Image(systemName: "line.3.horizontal.decrease.circle.fill")
                                    .font(.title)
                                    .foregroundColor(Color("brown"))
                            }
                            .popover(isPresented: $isShowingFilterSheet, arrowEdge: .top) {
                                FilterView(
                                    selectedSort: $selectedSort,
                                    isFilteringFavorites: $isFilteringFavorites
                                )
                                .presentationCompactAdaptation(.popover)
                            }
                            
                            Button{
                                isShowingLanguageSheet = true
                            } label: {
                                Image(systemName: "globe")                                              .font(.title)
                                            .foregroundColor(Color("brown"))
                            }
                            }
                        
                        .padding(.horizontal)
                        .sheet(isPresented: $isShowingLanguageSheet) {
                            LanguageSelectorView()
                        }

                        // MARK: - Category row
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(Category.allCases, id: \.self) { category in
                                    CategoryFilterButton(
                                        category: category,
                                        selectedFilter: $viewModel.selectedFilter
                                    )
                                    .onTapGesture {
                                        viewModel.selectedFilter =
                                        (viewModel.selectedFilter == category) ? nil : category
                                        viewModel.loadPlaces()
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }

                        // MARK: - Title
                        Text("NearBy")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(Color("brown"))
                            .padding(.horizontal)

                        // MARK: - Status / error / empty states
                        if viewModel.isLoading {
                            ProgressView("Loading…")
                                .padding(.horizontal)

                        } else if let error = viewModel.errorMessage {
                            Text("Error: \(error)")
                                .foregroundColor(.red)
                                .padding(.horizontal)

                        } else if viewModel.places.isEmpty {
                            Text("No places found.")
                                .foregroundColor(.gray)
                                .padding(.horizontal)

                        } else {

                            // ✅ Places list
                            ForEach(viewModel.places) { place in
                                ZStack {

                                    NavigationLink {
                                        PlaceDetailView(place: place)
                                            .environmentObject(viewModel)
                                    } label: {
                                        NearbyPlaceCardForPlace(place: place)
                                            .padding(.horizontal)
                                    }
                                    .buttonStyle(.plain)

                                    // ✅ Heart overlay
                                    VStack {
                                        HStack {
                                            Spacer()

                                            Button {
                                                viewModel.toggleFavorite(place)
                                            } label: {
                                                ZStack {
                                                    Circle()
                                                        .fill(Color("brown"))
                                                        .frame(width: 34, height: 34)

                                                    Image(systemName: viewModel.isFavorite(place) ? "heart.fill" : "heart")
                                                        .foregroundColor(Color("orange"))
                                                        .font(.system(size: 16, weight: .semibold))
                                                }
                                            }
                                            .buttonStyle(.plain)
                                            .padding(.trailing, 24)
                                            .padding(.top, 8)
                                        }

                                        Spacer()
                                    }
                                    .padding(.horizontal)
                                    .padding(.vertical, 6)
                                }
                            }
                        }
                    }
                    .padding(.bottom, 50)
                }
                .background(Color("white"))
                .cornerRadius(20, corners: [.topLeft, .topRight])
            }
        }
    }
}

// MARK: - Simple card (NO PHOTOS)
struct NearbyPlaceCardForPlace: View {
    let place: Place

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color("gray").opacity(0.25))
                    .frame(height: 150)
                    .overlay(
                        // Big icon in center
                        Image(systemName: place.category.rawValue)
                            .font(.system(size: 48, weight: .semibold))
                            .foregroundColor(Color("brown").opacity(0.7))
                    )

                // Bottom title bar
                HStack(spacing: 10) {
                    Image(systemName: place.category.rawValue)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)

                    Text(place.name)
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(1)

                    Spacer()
                }
                .padding()
                .background(
                    LinearGradient(
                        colors: [Color.black.opacity(0.0), Color.black.opacity(0.55)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(15)
            }

            Text(place.address ?? "No address available")
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}

// MARK: - Category Filter Button
struct CategoryFilterButton: View {
    let category: Category
    @Binding var selectedFilter: Category?

    var isSelected: Bool { selectedFilter == category }

    var body: some View {
        Button {
            selectedFilter = isSelected ? nil : category
        } label: {
            Image(systemName: category.rawValue)
                .font(.title3)
                .foregroundColor(isSelected ? Color("white") : Color("brown"))
                .padding(15)
                .background(isSelected ? Color("brown") : Color("gray"))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

