//
//  ApplePlacesService.swift
//  Map
//
//  Created by Norah Khalid on 13/12/2025.
//

import Foundation
import MapKit
import CoreLocation

final class ApplePlacesService {

    static let shared = ApplePlacesService()
    private init() {}

    private static let citySpan = MKCoordinateSpan(latitudeDelta: 0.18, longitudeDelta: 0.18)
    // ~18-20km across — covers a full city while staying anchored to "near you"

    func fetchNearbyPlaces(
        category: Category,
        latitude: Double,
        longitude: Double,
        completion: @escaping (Result<[Place], Error>) -> Void
    ) {
        let region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
            span: Self.citySpan
        )

        let request = MKLocalPointsOfInterestRequest(coordinateRegion: region)
        request.pointOfInterestFilter = MKPointOfInterestFilter(including: category.poiCategories)

        runSearch(request: request, category: category, completion: completion)
    }

    /// ✅ Used when no category filter is selected — searches across all your app's categories at once.
    func fetchAllNearbyPlaces(
        latitude: Double,
        longitude: Double,
        completion: @escaping (Result<[Place], Error>) -> Void
    ) {
        let region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
            span: Self.citySpan
        )

        let allCategories = Category.allCases.flatMap { $0.poiCategories }
        let uniqueCategories = Array(Set(allCategories))

        let request = MKLocalPointsOfInterestRequest(coordinateRegion: region)
        request.pointOfInterestFilter = MKPointOfInterestFilter(including: uniqueCategories)

        let search = MKLocalSearch(request: request)
        search.start { response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            let places: [Place] = response?.mapItems.compactMap { item in
                guard let name = item.name else { return nil }
                let coord = item.placemark.coordinate
                let stableId = "\(name.lowercased())|\(coord.latitude)|\(coord.longitude)"

                // best-effort: map back to one of your app categories based on the POI's own category
                let matchedCategory = Category.allCases.first {
                    guard let poiCategory = item.pointOfInterestCategory else { return false }
                    return $0.poiCategories.contains(poiCategory)
                } ?? .more

                return Place(
                    id: stableId,
                    name: name,
                    address: item.placemark.title,
                    coordinate: coord,
                    category: matchedCategory
                )
            } ?? []

            completion(.success(places))
        }
    }

    // Shared helper so fetchNearbyPlaces doesn't duplicate the response-parsing code
    private func runSearch(
        request: MKLocalPointsOfInterestRequest,
        category: Category,
        completion: @escaping (Result<[Place], Error>) -> Void
    ) {
        let search = MKLocalSearch(request: request)
        search.start { response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            let places: [Place] = response?.mapItems.compactMap { item in
                guard let name = item.name else { return nil }
                let coord = item.placemark.coordinate
                let stableId = "\(name.lowercased())|\(coord.latitude)|\(coord.longitude)"

                return Place(
                    id: stableId,
                    name: name,
                    address: item.placemark.title,
                    coordinate: coord,
                    category: category
                )
            } ?? []

            completion(.success(places))
        }
    }
}
