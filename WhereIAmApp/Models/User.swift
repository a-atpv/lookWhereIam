//
//  User.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import Foundation

// MARK: - User Model
struct User: BaseModel {
    let id: String
    let name: String
    let email: String
    let avatar: String?
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, email, avatar
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - User Location Model
struct UserLocation: BaseModel {
    let id: String
    let userId: String
    let latitude: Double
    let longitude: Double
    let address: String?
    let timestamp: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case latitude, longitude, address, timestamp
    }
}

// MARK: - Location Update Request
struct LocationUpdateRequest: Codable {
    let latitude: Double
    let longitude: Double
    let address: String?
}
