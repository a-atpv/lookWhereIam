//
//  LocationService.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import Foundation
import Combine
import CoreLocation

// MARK: - Location Service Protocol
protocol LocationServiceProtocol {
    func updateLocation(userId: String, location: LocationUpdateRequest) -> AnyPublisher<UserLocation, NetworkError>
    func getLocationHistory(userId: String) -> AnyPublisher<[UserLocation], NetworkError>
    func getCurrentLocation(userId: String) -> AnyPublisher<UserLocation, NetworkError>
}

// MARK: - Location Service Implementation
class LocationService: LocationServiceProtocol {
    private let networkManager = NetworkManager.shared
    
    func updateLocation(userId: String, location: LocationUpdateRequest) -> AnyPublisher<UserLocation, NetworkError> {
        return Future<UserLocation, NetworkError> { promise in
            self.networkManager.request(
                endpoint: WhereIAmAPI.updateLocation(userId: userId, location: location),
                responseType: APIResponseModel<UserLocation>.self
            ) { result in
                switch result {
                case .success(let response):
                    if let location = response.data {
                        promise(.success(location))
                    } else {
                        promise(.failure(.noData))
                    }
                case .failure(let error):
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    func getLocationHistory(userId: String) -> AnyPublisher<[UserLocation], NetworkError> {
        return Future<[UserLocation], NetworkError> { promise in
            self.networkManager.request(
                endpoint: WhereIAmAPI.getLocationHistory(userId: userId),
                responseType: APIResponseModel<[UserLocation]>.self
            ) { result in
                switch result {
                case .success(let response):
                    if let locations = response.data {
                        promise(.success(locations))
                    } else {
                        promise(.failure(.noData))
                    }
                case .failure(let error):
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    func getCurrentLocation(userId: String) -> AnyPublisher<UserLocation, NetworkError> {
        return Future<UserLocation, NetworkError> { promise in
            self.networkManager.request(
                endpoint: WhereIAmAPI.getCurrentLocation(userId: userId),
                responseType: APIResponseModel<UserLocation>.self
            ) { result in
                switch result {
                case .success(let response):
                    if let location = response.data {
                        promise(.success(location))
                    } else {
                        promise(.failure(.noData))
                    }
                case .failure(let error):
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
}

// MARK: - Location Manager Helper
class LocationManager: NSObject, ObservableObject {
    private let locationManager = CLLocationManager()
    @Published var location: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
    }
    
    func requestLocation() {
        locationManager.requestLocation()
    }
    
    func startUpdatingLocation() {
        locationManager.startUpdatingLocation()
    }
    
    func stopUpdatingLocation() {
        locationManager.stopUpdatingLocation()
    }
}

// MARK: - CLLocationManagerDelegate
extension LocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        DispatchQueue.main.async {
            self.location = location
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        DispatchQueue.main.async {
            self.authorizationStatus = status
        }
    }
}
