//
//  ContentView.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var userViewModel = UserViewModel()
    @StateObject private var locationViewModel = LocationViewModel()
    
    var body: some View {
        Group {
            if authViewModel.state.isAuthenticated {
                MainTabView()
                    .environmentObject(userViewModel)
                    .environmentObject(locationViewModel)
            } else {
                LoginView()
                    .environmentObject(authViewModel)
            }
        }
        .onAppear {
            // Проверяем статус авторизации при запуске
            if authViewModel.state.isAuthenticated {
                userViewModel.handle(.loadUser(id: authViewModel.state.currentUser?.id ?? ""))
            }
        }
    }
}

#Preview {
    ContentView()
}
