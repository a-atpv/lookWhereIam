//
//  HomeView.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var userViewModel: UserViewModel
    @EnvironmentObject private var locationViewModel: LocationViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Welcome Section
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Welcome back!")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        if let user = userViewModel.state.user {
                            Text("Hello, \(user.name)")
                                .font(.title3)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // Current Location Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "location.circle.fill")
                                .foregroundColor(.blue)
                            Text("Current Location")
                                .font(.headline)
                        }
                        
                        if let location = locationViewModel.state.currentLocation {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Latitude: \(location.latitude, specifier: "%.6f")")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Text("Longitude: \(location.longitude, specifier: "%.6f")")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                if let address = location.address {
                                    Text(address)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                }
                                
                                Text("Updated: \(location.timestamp, style: .relative)")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        } else {
                            Text("No location data available")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    // Location Actions
                    VStack(spacing: 12) {
                        Button(action: {
                            locationViewModel.handle(.requestLocationPermission)
                        }) {
                            HStack {
                                Image(systemName: "location.fill")
                                Text("Update Location")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        
                        Button(action: {
                            if let userId = userViewModel.state.user?.id {
                                locationViewModel.handle(.loadLocationHistory(userId: userId))
                            }
                        }) {
                            HStack {
                                Image(systemName: "clock.fill")
                                Text("View History")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                    }
                    
                    // Error Message
                    if let errorMessage = locationViewModel.state.errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Where I Am")
            .refreshable {
                // Refresh location data
                if let userId = userViewModel.state.user?.id {
                    locationViewModel.handle(.loadCurrentLocation(userId: userId))
                }
            }
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(UserViewModel())
        .environmentObject(LocationViewModel())
}
