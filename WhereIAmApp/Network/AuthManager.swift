//
//  AuthManager.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import Foundation

// MARK: - Auth Manager
class AuthManager: ObservableObject {
    static let shared = AuthManager()
    
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    
    private let userDefaults = UserDefaults.standard
    private let accessTokenKey = "access_token"
    private let refreshTokenKey = "refresh_token"
    private let userDataKey = "user_data"
    
    var accessToken: String? {
        return userDefaults.string(forKey: accessTokenKey)
    }
    
    private var refreshToken: String? {
        return userDefaults.string(forKey: refreshTokenKey)
    }
    
    private init() {
        checkAuthenticationStatus()
    }
    
    // MARK: - Authentication Methods
    func login(accessToken: String, refreshToken: String, user: User) {
        userDefaults.set(accessToken, forKey: accessTokenKey)
        userDefaults.set(refreshToken, forKey: refreshTokenKey)
        
        if let userData = try? JSONEncoder().encode(user) {
            userDefaults.set(userData, forKey: userDataKey)
        }
        
        DispatchQueue.main.async {
            self.isAuthenticated = true
            self.currentUser = user
        }
    }
    
    func logout() {
        userDefaults.removeObject(forKey: accessTokenKey)
        userDefaults.removeObject(forKey: refreshTokenKey)
        userDefaults.removeObject(forKey: userDataKey)
        
        DispatchQueue.main.async {
            self.isAuthenticated = false
            self.currentUser = nil
        }
    }
    
    func refreshAccessToken(completion: @escaping (Bool) -> Void) {
        guard let refreshToken = refreshToken else {
            completion(false)
            return
        }
        
        NetworkManager.shared.request(
            endpoint: WhereIAmAPI.refreshToken(token: refreshToken),
            responseType: APIResponseModel<AuthResponse>.self
        ) { result in
            switch result {
            case .success(let response):
                if let authData = response.data {
                    self.userDefaults.set(authData.accessToken, forKey: self.accessTokenKey)
                    completion(true)
                } else {
                    completion(false)
                }
            case .failure:
                completion(false)
            }
        }
    }
    
    private func checkAuthenticationStatus() {
        if let _ = accessToken,
           let userData = userDefaults.data(forKey: userDataKey),
           let user = try? JSONDecoder().decode(User.self, from: userData) {
            DispatchQueue.main.async {
                self.isAuthenticated = true
                self.currentUser = user
            }
        }
    }
}

// MARK: - Auth Response Model
struct AuthResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let user: User
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case user
    }
}
