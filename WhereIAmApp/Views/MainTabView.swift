//
//  MainTabView.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var userViewModel: UserViewModel
    @EnvironmentObject private var locationViewModel: LocationViewModel
    @StateObject private var authViewModel = AuthViewModel()
    
    var body: some View {
        TabView {
            HomeView()
                .environmentObject(userViewModel)
                .environmentObject(locationViewModel)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            LocationView()
                .environmentObject(locationViewModel)
                .tabItem {
                    Image(systemName: "location.fill")
                    Text("Location")
                }
            
            ProfileView()
                .environmentObject(userViewModel)
                .environmentObject(authViewModel)
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(UserViewModel())
        .environmentObject(LocationViewModel())
}
