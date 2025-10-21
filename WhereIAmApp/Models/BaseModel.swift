//
//  BaseModel.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import Foundation

// MARK: - Base Model Protocol
protocol BaseModel: Codable, Identifiable {
    var id: String { get }
}

// MARK: - API Response Protocol
protocol APIResponse: Codable {
    associatedtype DataType: Codable
    var data: DataType? { get }
    var message: String? { get }
    var success: Bool { get }
}

// MARK: - Generic API Response
struct APIResponseModel<T: Codable>: APIResponse {
    let data: T?
    let message: String?
    let success: Bool
    
    enum CodingKeys: String, CodingKey {
        case data, message, success
    }
}

// MARK: - Error Response
struct ErrorResponse: Codable {
    let message: String
    let code: Int?
    let details: [String: String]?
}
