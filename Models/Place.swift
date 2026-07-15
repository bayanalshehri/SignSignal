//
//  Place.swift
//  Map
//
//  Created by Bayan Alshehri on 11/06/1447 AH.
//
import Foundation
import CoreLocation

/// Clean model used by your UI
struct Place: Identifiable {
    let id: String           // Google place_id
    let name: String
    let address: String?
    let coordinate: CLLocationCoordinate2D
    let category: Category   // your existing enum with icons
}
