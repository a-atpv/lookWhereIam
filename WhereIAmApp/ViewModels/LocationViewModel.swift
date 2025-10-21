//
//  LocationViewModel.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import Foundation
import Combine
import CoreLocation

// MARK: - Location ViewModel State
struct LocationState {
    var currentLocation: UserLocation?
    var locationHistory: [UserLocation] = []
    var isLoading: Bool = false
    var errorMessage: String?
    var authorizationStatus: CLAuthorizationStatus = .notDetermined
}

// MARK: - Location ViewModel Actions
enum LocationAction {
    case updateLocation(latitude: Double, longitude: Double, address: String?)
    case loadLocationHistory(userId: String)
    case loadCurrentLocation(userId: String)
    case requestLocationPermission
    case clearError
}

// MARK: - Location ViewModel
class LocationViewModel: ObservableObject, BaseViewModel {
    typealias State = LocationState
    typealias Action = LocationAction
    
    @Published var state = LocationState()
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    var cancellables = Set<AnyCancellable>()
    
    private let locationService: LocationServiceProtocol
    private let locationManager: LocationManager
    private let authManager = AuthManager.shared
    
    init(locationService: LocationServiceProtocol = LocationService()) {
        self.locationService = locationService
        self.locationManager = LocationManager()
        
        // Подписываемся на изменения статуса авторизации локации
        locationManager.$authorizationStatus
            .assign(to: \.state.authorizationStatus, on: self)
            .store(in: &cancellables)
        
        // Подписываемся на изменения локации
        locationManager.$location
            .compactMap { $0 }
            .sink { [weak self] location in
                self?.handleLocationUpdate(location)
            }
            .store(in: &cancellables)
    }
    
    func handle(_ action: Action) {
        switch action {
        case .updateLocation(let latitude, let longitude, let address):
            updateLocation(latitude: latitude, longitude: longitude, address: address)
        case .loadLocationHistory(let userId):
            loadLocationHistory(userId: userId)
        case .loadCurrentLocation(let userId):
            loadCurrentLocation(userId: userId)
        case .requestLocationPermission:
            requestLocationPermission()
        case .clearError:
            clearError()
            state.errorMessage = nil
        }
    }
    
    private func updateLocation(latitude: Double, longitude: Double, address: String?) {
        guard let userId = authManager.currentUser?.id else {
            handleError(NetworkError.unauthorized)
            state.errorMessage = NetworkError.unauthorized.localizedDescription
            return
        }
        
        setLoading(true)
        clearError()
        state.isLoading = true
        state.errorMessage = nil
        
        let locationRequest = LocationUpdateRequest(
            latitude: latitude,
            longitude: longitude,
            address: address
        )
        
        locationService.updateLocation(userId: userId, location: locationRequest)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.setLoading(false)
                    self?.state.isLoading = false
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                        self?.state.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] location in
                    self?.state.currentLocation = location
                }
            )
            .store(in: &cancellables)
    }
    
    private func loadLocationHistory(userId: String) {
        setLoading(true)
        clearError()
        state.isLoading = true
        state.errorMessage = nil
        
        locationService.getLocationHistory(userId: userId)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.setLoading(false)
                    self?.state.isLoading = false
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                        self?.state.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] locations in
                    self?.state.locationHistory = locations
                }
            )
            .store(in: &cancellables)
    }
    
    private func loadCurrentLocation(userId: String) {
        setLoading(true)
        clearError()
        state.isLoading = true
        state.errorMessage = nil
        
        locationService.getCurrentLocation(userId: userId)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.setLoading(false)
                    self?.state.isLoading = false
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                        self?.state.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] location in
                    self?.state.currentLocation = location
                }
            )
            .store(in: &cancellables)
    }
    
    private func requestLocationPermission() {
        locationManager.requestLocation()
    }
    
    private func handleLocationUpdate(_ location: CLLocation) {
        // Автоматически обновляем локацию при получении новых координат
        let address = "Current Location" // Можно добавить геокодирование
        handle(.updateLocation(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            address: address
        ))
    }
    
    func startLocationTracking() {
        locationManager.startUpdatingLocation()
    }
    
    func stopLocationTracking() {
        locationManager.stopUpdatingLocation()
    }
    
    // MARK: - BaseViewModel Methods
    func handleError(_ error: Error) {
        DispatchQueue.main.async {
            self.isLoading = false
            self.errorMessage = error.localizedDescription
        }
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    func setLoading(_ loading: Bool) {
        DispatchQueue.main.async {
            self.isLoading = loading
        }
    }
    
    deinit {
        cancellables.removeAll()
    }
}
