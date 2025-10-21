//
//  UserService.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import Foundation
import Combine

// MARK: - User Service Protocol
protocol UserServiceProtocol {
    func getUser(id: String) -> AnyPublisher<User, NetworkError>
    func updateUser(id: String, userData: [String: Any]) -> AnyPublisher<User, NetworkError>
    func deleteUser(id: String) -> AnyPublisher<Void, NetworkError>
}

// MARK: - User Service Implementation
class UserService: UserServiceProtocol {
    private let networkManager = NetworkManager.shared
    
    func getUser(id: String) -> AnyPublisher<User, NetworkError> {
        return Future<User, NetworkError> { promise in
            self.networkManager.request(
                endpoint: WhereIAmAPI.getUser(id: id),
                responseType: APIResponseModel<User>.self
            ) { result in
                switch result {
                case .success(let response):
                    if let user = response.data {
                        promise(.success(user))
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
    
    func updateUser(id: String, userData: [String: Any]) -> AnyPublisher<User, NetworkError> {
        return Future<User, NetworkError> { promise in
            self.networkManager.request(
                endpoint: WhereIAmAPI.updateUser(id: id, userData: userData),
                responseType: APIResponseModel<User>.self
            ) { result in
                switch result {
                case .success(let response):
                    if let user = response.data {
                        promise(.success(user))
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
    
    func deleteUser(id: String) -> AnyPublisher<Void, NetworkError> {
        return Future<Void, NetworkError> { promise in
            self.networkManager.request(
                endpoint: WhereIAmAPI.deleteUser(id: id),
                responseType: APIResponseModel<EmptyResponse>.self
            ) { result in
                switch result {
                case .success:
                    promise(.success(()))
                case .failure(let error):
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
}

// MARK: - Empty Response Model
struct EmptyResponse: Codable {}
