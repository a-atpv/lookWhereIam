//
//  AuthViewModel.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import Foundation
import Combine

// MARK: - Auth ViewModel State
struct AuthState {
    var isAuthenticated: Bool = false
    var currentUser: User?
    var isLoading: Bool = false
    var errorMessage: String?
    var loginEmail: String = ""
    var loginPassword: String = ""
    var registerName: String = ""
    var registerEmail: String = ""
    var registerPassword: String = ""
}

// MARK: - Auth ViewModel Actions
enum AuthAction {
    case login(email: String, password: String)
    case register(name: String, email: String, password: String)
    case logout
    case clearError
    case updateLoginEmail(String)
    case updateLoginPassword(String)
    case updateRegisterName(String)
    case updateRegisterEmail(String)
    case updateRegisterPassword(String)
}

// MARK: - Auth ViewModel
class AuthViewModel: ObservableObject, BaseViewModel {
    typealias State = AuthState
    typealias Action = AuthAction
    
    @Published var state = AuthState()
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    var cancellables = Set<AnyCancellable>()
    
    private let networkManager = NetworkManager.shared
    private let authManager = AuthManager.shared
    
    init() {
        // Подписываемся на изменения авторизации
        authManager.$isAuthenticated
            .assign(to: \.state.isAuthenticated, on: self)
            .store(in: &cancellables)
        
        authManager.$currentUser
            .assign(to: \.state.currentUser, on: self)
            .store(in: &cancellables)
    }
    
    func handle(_ action: Action) {
        switch action {
        case .login(let email, let password):
            login(email: email, password: password)
        case .register(let name, let email, let password):
            register(name: name, email: email, password: password)
        case .logout:
            logout()
        case .clearError:
            clearError()
            state.errorMessage = nil
        case .updateLoginEmail(let email):
            state.loginEmail = email
        case .updateLoginPassword(let password):
            state.loginPassword = password
        case .updateRegisterName(let name):
            state.registerName = name
        case .updateRegisterEmail(let email):
            state.registerEmail = email
        case .updateRegisterPassword(let password):
            state.registerPassword = password
        }
    }
    
    private func login(email: String, password: String) {
        setLoading(true)
        clearError()
        state.isLoading = true
        state.errorMessage = nil
        
        networkManager.request(
            endpoint: WhereIAmAPI.login(email: email, password: password),
            responseType: APIResponseModel<AuthResponse>.self
        ) { [weak self] result in
            DispatchQueue.main.async {
                self?.setLoading(false)
                self?.state.isLoading = false
                
                switch result {
                case .success(let response):
                    if let authData = response.data {
                        self?.authManager.login(
                            accessToken: authData.accessToken,
                            refreshToken: authData.refreshToken,
                            user: authData.user
                        )
                    } else {
                        self?.handleError(NetworkError.noData)
                        self?.state.errorMessage = NetworkError.noData.localizedDescription
                    }
                case .failure(let error):
                    self?.handleError(error)
                    self?.state.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func register(name: String, email: String, password: String) {
        setLoading(true)
        clearError()
        state.isLoading = true
        state.errorMessage = nil
        
        let userData: [String: Any] = [
            "name": name,
            "email": email,
            "password": password
        ]
        
        networkManager.request(
            endpoint: WhereIAmAPI.register(userData: userData),
            responseType: APIResponseModel<AuthResponse>.self
        ) { [weak self] result in
            DispatchQueue.main.async {
                self?.setLoading(false)
                self?.state.isLoading = false
                
                switch result {
                case .success(let response):
                    if let authData = response.data {
                        self?.authManager.login(
                            accessToken: authData.accessToken,
                            refreshToken: authData.refreshToken,
                            user: authData.user
                        )
                    } else {
                        self?.handleError(NetworkError.noData)
                        self?.state.errorMessage = NetworkError.noData.localizedDescription
                    }
                case .failure(let error):
                    self?.handleError(error)
                    self?.state.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func logout() {
        authManager.logout()
        
        // Очищаем поля формы
        state.loginEmail = ""
        state.loginPassword = ""
        state.registerName = ""
        state.registerEmail = ""
        state.registerPassword = ""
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
