//
//  LocationView.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import SwiftUI
import MapKit

struct LocationView: View {
    @EnvironmentObject private var locationViewModel: LocationViewModel
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )
    
    var body: some View {
        NavigationView {
            VStack {
                // Map View
                Map(coordinateRegion: $region, annotationItems: mapAnnotations) { annotation in
                    MapPin(coordinate: annotation.coordinate, tint: .red)
                }
                .frame(height: 300)
                .cornerRadius(12)
//                .onChange(of: locationViewModel.state.currentLocation) { location in
//                    if let location = location {
//                        region.center = CLLocationCoordinate2D(
//                            latitude: location.latitude,
//                            longitude: location.longitude
//                        )
//                    }
//                }
                
                // Location Details
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        // Current Location
                        if let currentLocation = locationViewModel.state.currentLocation {
                            LocationDetailCard(
                                title: "Current Location",
                                location: currentLocation,
                                isCurrent: true
                            )
                        }
                        
                        // Location History
                        if !locationViewModel.state.locationHistory.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Location History")
                                    .font(.headline)
                                
                                ForEach(locationViewModel.state.locationHistory.prefix(5)) { location in
                                    LocationDetailCard(
                                        title: "History",
                                        location: location,
                                        isCurrent: false
                                    )
                                }
                            }
                        }
                        
                        // Permission Status
                        PermissionStatusView()
                            .environmentObject(locationViewModel)
                    }
                    .padding()
                }
            }
            .navigationTitle("Location")
            .onAppear {
                locationViewModel.startLocationTracking()
            }
            .onDisappear {
                locationViewModel.stopLocationTracking()
            }
        }
    }
    
    private var mapAnnotations: [LocationAnnotation] {
        var annotations: [LocationAnnotation] = []
        
        if let currentLocation = locationViewModel.state.currentLocation {
            annotations.append(LocationAnnotation(
                coordinate: CLLocationCoordinate2D(
                    latitude: currentLocation.latitude,
                    longitude: currentLocation.longitude
                ),
                title: "Current Location"
            ))
        }
        
        return annotations
    }
}

struct LocationDetailCard: View {
    let title: String
    let location: UserLocation
    let isCurrent: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                if isCurrent {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                }
            }
            
            Text("Lat: \(location.latitude, specifier: "%.6f")")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("Lng: \(location.longitude, specifier: "%.6f")")
                .font(.caption)
                .foregroundColor(.secondary)
            
            if let address = location.address {
                Text(address)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(location.timestamp, style: .relative)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct PermissionStatusView: View {
    @EnvironmentObject private var locationViewModel: LocationViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Location Permission")
                .font(.headline)
            
            HStack {
                Image(systemName: permissionIcon)
                    .foregroundColor(permissionColor)
                
                Text(permissionText)
                    .font(.subheadline)
            }
            
            if locationViewModel.state.authorizationStatus == .denied {
                Text("Please enable location access in Settings")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    private var permissionIcon: String {
        switch locationViewModel.state.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            return "checkmark.circle.fill"
        case .denied, .restricted:
            return "xmark.circle.fill"
        case .notDetermined:
            return "questionmark.circle.fill"
        @unknown default:
            return "questionmark.circle.fill"
        }
    }
    
    private var permissionColor: Color {
        switch locationViewModel.state.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            return .green
        case .denied, .restricted:
            return .red
        case .notDetermined:
            return .orange
        @unknown default:
            return .orange
        }
    }
    
    private var permissionText: String {
        switch locationViewModel.state.authorizationStatus {
        case .authorizedWhenInUse:
            return "Authorized (When In Use)"
        case .authorizedAlways:
            return "Authorized (Always)"
        case .denied:
            return "Denied"
        case .restricted:
            return "Restricted"
        case .notDetermined:
            return "Not Determined"
        @unknown default:
            return "Unknown"
        }
    }
}

struct LocationAnnotation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let title: String
}

#Preview {
    LocationView()
        .environmentObject(LocationViewModel())
}
