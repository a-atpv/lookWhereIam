//
//  UserViewModel.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import Foundation
import Combine

// MARK: - User ViewModel State
struct UserState {
    var user: User?
    var isAuthenticated: Bool = false
    var isLoading: Bool = false
    var errorMessage: String?
}

// MARK: - User ViewModel Actions
enum UserAction {
    case loadUser(id: String)
    case updateUser(id: String, name: String, email: String)
    case deleteUser(id: String)
    case clearError
}

// MARK: - User ViewModel
class UserViewModel: ObservableObject, BaseViewModel {
    typealias State = UserState
    typealias Action = UserAction
    
    @Published var state = UserState()
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    var cancellables = Set<AnyCancellable>()
    
    private let userService: UserServiceProtocol
    private let authManager = AuthManager.shared
    
    init(userService: UserServiceProtocol = UserService()) {
        self.userService = userService
        
        // Подписываемся на изменения авторизации
        authManager.$isAuthenticated
            .assign(to: \.state.isAuthenticated, on: self)
            .store(in: &cancellables)
        
        authManager.$currentUser
            .assign(to: \.state.user, on: self)
            .store(in: &cancellables)
    }
    
    func handle(_ action: Action) {
        switch action {
        case .loadUser(let id):
            loadUser(id: id)
        case .updateUser(let id, let name, let email):
            updateUser(id: id, name: name, email: email)
        case .deleteUser(let id):
            deleteUser(id: id)
        case .clearError:
            clearError()
            state.errorMessage = nil
        }
    }
    
    private func loadUser(id: String) {
        setLoading(true)
        clearError()
        state.isLoading = true
        state.errorMessage = nil
        
        userService.getUser(id: id)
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
                receiveValue: { [weak self] user in
                    self?.state.user = user
                }
            )
            .store(in: &cancellables)
    }
    
    private func updateUser(id: String, name: String, email: String) {
        setLoading(true)
        clearError()
        state.isLoading = true
        state.errorMessage = nil
        
        let userData: [String: Any] = [
            "name": name,
            "email": email
        ]
        
        userService.updateUser(id: id, userData: userData)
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
                receiveValue: { [weak self] user in
                    self?.state.user = user
                    // Обновляем пользователя в AuthManager
                    self?.authManager.currentUser = user
                }
            )
            .store(in: &cancellables)
    }
    
    private func deleteUser(id: String) {
        setLoading(true)
        clearError()
        state.isLoading = true
        state.errorMessage = nil
        
        userService.deleteUser(id: id)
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
                receiveValue: { [weak self] _ in
                    // Выходим из системы после удаления пользователя
                    self?.authManager.logout()
                }
            )
            .store(in: &cancellables)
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
