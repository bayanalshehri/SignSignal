import Foundation
import MapKit


struct NearbyModels: Identifiable {
    let id = UUID()
    let name: String
    let address: String?
    let category: Category
    let distance: Double
    let rating: Double
    let dateAdded: Date
    var isFavorite: Bool
}

enum Category: String, CaseIterable, Identifiable {
    case work = "briefcase"
    case doctor = "stethoscope"
    case game = "car.fill"
    case fuel = "fuelpump"
    case cafe = "cup.and.saucer"
    case food = "fork.knife"
    case cart = "cart"
    case more = "ellipsis"

    var id: String { self.rawValue }
}


extension Category {
    /// ✅ For Apple Maps (MKLocalPointsOfInterestRequest) — language-agnostic, no text matching needed
    var poiCategories: [MKPointOfInterestCategory] {
        switch self {
        case .cafe:
            return [.cafe, .bakery]
        case .food:
            return [.restaurant, .foodMarket, .bakery]
        case .doctor:
            return [.hospital, .pharmacy]
        case .fuel:
            return [.gasStation]
        case .work:
            return [.store, .bank, .postOffice]
        case .game:
            return [.movieTheater, .amusementPark, .stadium, .nightlife]
        case .cart:
            return [.store, .foodMarket]
        case .more:
            return [.museum, .park, .library]
        }
    }
}

enum SortOption: String, CaseIterable, Identifiable {
    case closest = "Closest to Furthest"
    case volume = "Low Volume to Highest"
    var id: String { self.rawValue }
}

