import Foundation
import Combine
import CoreLocation

final class HomeViewModel: ObservableObject {

    @Published var places: [Place] = []
    @Published var locationManager = LocationManager()

    @Published var selectedFilter: Category? = nil
    @Published var searchText: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    @Published private(set) var favoritePlaceIDs: Set<String> = []

    private let service: ApplePlacesService
    private var cancellables = Set<AnyCancellable>()

    init(service: ApplePlacesService = .shared) {
        self.service = service
        print("✅ HomeViewModel init")

        locationManager.$userLocation
            .compactMap { $0 }
            .sink { [weak self] _ in
                print("📍 GPS ready → loading places")
                self?.loadPlaces()
            }
            .store(in: &cancellables)

        $selectedFilter
            .sink { [weak self] _ in
                print("🔁 Category changed → loading places")
                self?.loadPlaces()
            }
            .store(in: &cancellables)
        

        // optional: search filtering (local, no API)
        $searchText
            .debounce(for: .milliseconds(250), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                // If you want: re-load or filter local list
                // self?.loadPlaces()
            }
            .store(in: &cancellables)
    }

    func loadPlaces() {
        
        guard !isLoading else { return }
        
        guard let location = locationManager.userLocation else {
            print("📍 Waiting for user location...")
            return
        }

        isLoading = true
        errorMessage = nil

        if let category = selectedFilter {
            service.fetchNearbyPlaces(
                category: category,
                latitude: location.latitude,
                longitude: location.longitude
            ) { [weak self] result in
                DispatchQueue.main.async {
                    guard let self else { return }
                    self.isLoading = false

                    switch result {
                    case .success(let places):
                        self.places = places
                        print("✅ Loaded places:", places.count)

                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                        print("❌ API Error:", error.localizedDescription)
                    }
                }
            }
        } else {
            service.fetchAllNearbyPlaces(
                latitude: location.latitude,
                longitude: location.longitude
            ) { [weak self] result in
                DispatchQueue.main.async {
                    guard let self else { return }
                    self.isLoading = false

                    switch result {
                    case .success(let places):
                        self.places = places
                        print("✅ Loaded places:", places.count)

                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                        print("❌ API Error:", error.localizedDescription)
                    }
                }
            }
        }
    }
    
    @MainActor
    func search() async {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        // If search is empty, go back to nearby list
        guard !q.isEmpty else {
            loadPlaces()
            return
        }

        // ✅ For now: simple local search (no API call)
        // This filters the already loaded places list
//        places = places.filter {
//            $0.name.localizedCaseInsensitiveContains(q) ||
//            //$0.address.localizedCaseInsensitiveContains(q)
//        }
    }

    func isFavorite(_ place: Place) -> Bool {
        favoritePlaceIDs.contains(place.id)
    }

    func toggleFavorite(_ place: Place) {
        if favoritePlaceIDs.contains(place.id) {
            favoritePlaceIDs.remove(place.id)
        } else {
            favoritePlaceIDs.insert(place.id)
        }
    }
}

