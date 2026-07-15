//
//  LocationManager.swift
//  Map
//
//  Created by Bayan Alshehri on 17/06/1447 AH.
//

import Foundation
import CoreLocation
import Combine   // ✅ THIS fixes your ObservableObject + @Published errors

final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {

    private let manager = CLLocationManager()

    @Published var userLocation: CLLocationCoordinate2D?
    @Published var permissionDenied = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        requestPermission()
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let coord = locations.first?.coordinate else { return }

        print("📍 LOCATION RECEIVED:", coord.latitude, coord.longitude)

        userLocation = coord
        
        manager.stopUpdatingLocation()
    }


    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error:", error.localizedDescription)
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {

        print("🔐 Authorization status:", manager.authorizationStatus.rawValue)

        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            print("✅ Permission granted → starting location updates")
            manager.startUpdatingLocation()

        case .denied, .restricted:
            print("❌ Permission denied")
            permissionDenied = true

        case .notDetermined:
            print("⏳ Permission not determined yet")

        @unknown default:
            break
        }
    }

}

