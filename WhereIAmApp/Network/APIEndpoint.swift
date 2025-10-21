//
//  APIEndpoint.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import Foundation
import Alamofire

// MARK: - API Endpoint Protocol
protocol APIEndpoint {
    var path: String { get }
    var method: HTTPMethod { get }
    var parameters: Parameters? { get }
    var encoding: ParameterEncoding { get }
    var headers: HTTPHeaders? { get }
}

// MARK: - API Endpoints
enum WhereIAmAPI {
    // MARK: - User Endpoints
    case getUser(id: String)
    case updateUser(id: String, userData: [String: Any])
    case deleteUser(id: String)
    
    // MARK: - Location Endpoints
    case updateLocation(userId: String, location: LocationUpdateRequest)
    case getLocationHistory(userId: String)
    case getCurrentLocation(userId: String)
    
    // MARK: - Auth Endpoints
    case login(email: String, password: String)
    case register(userData: [String: Any])
    case refreshToken(token: String)
    case logout
}

// MARK: - API Endpoint Implementation
extension WhereIAmAPI: APIEndpoint {
    var path: String {
        switch self {
        case .getUser(let id):
            return "/users/\(id)"
        case .updateUser(let id, _):
            return "/users/\(id)"
        case .deleteUser(let id):
            return "/users/\(id)"
        case .updateLocation(let userId, _):
            return "/users/\(userId)/location"
        case .getLocationHistory(let userId):
            return "/users/\(userId)/locations"
        case .getCurrentLocation(let userId):
            return "/users/\(userId)/location/current"
        case .login:
            return "/auth/login"
        case .register:
            return "/auth/register"
        case .refreshToken:
            return "/auth/refresh"
        case .logout:
            return "/auth/logout"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getUser, .getLocationHistory, .getCurrentLocation:
            return .get
        case .updateUser, .updateLocation, .login, .register, .refreshToken:
            return .post
        case .deleteUser, .logout:
            return .delete
        }
    }
    
    var parameters: Parameters? {
        switch self {
        case .getUser, .deleteUser, .getLocationHistory, .getCurrentLocation, .logout:
            return nil
        case .updateUser(_, let userData):
            return userData
        case .updateLocation(_, let location):
            return try? location.asDictionary()
        case .login(let email, let password):
            return ["email": email, "password": password]
        case .register(let userData):
            return userData
        case .refreshToken(let token):
            return ["refresh_token": token]
        }
    }
    
    var encoding: ParameterEncoding {
        switch self {
        case .getUser, .getLocationHistory, .getCurrentLocation, .deleteUser, .logout:
            return URLEncoding.default
        default:
            return JSONEncoding.default
        }
    }
    
    var headers: HTTPHeaders? {
        var headers = HTTPHeaders()
        headers.add(.contentType("application/json"))
        headers.add(.accept("application/json"))
        
        // Добавить токен авторизации если есть
        if let token = AuthManager.shared.accessToken {
            headers.add(.authorization("Bearer \(token)"))
        }
        
        return headers
    }
}

// MARK: - Extensions
extension Encodable {
    func asDictionary() throws -> [String: Any] {
        let data = try JSONEncoder().encode(self)
        guard let dictionary = try JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String: Any] else {
            throw NSError(domain: "EncodingError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to encode object"])
        }
        return dictionary
    }
}
