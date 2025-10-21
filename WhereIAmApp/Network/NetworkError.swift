//
//  NetworkError.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import Foundation
import Alamofire

// MARK: - Network Error
enum NetworkError: Error, LocalizedError {
    case networkError(AFError)
    case decodingError(Error)
    case noData
    case invalidURL
    case unauthorized
    case forbidden
    case notFound
    case serverError(Int)
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        case .noData:
            return "No data received"
        case .invalidURL:
            return "Invalid URL"
        case .unauthorized:
            return "Unauthorized access"
        case .forbidden:
            return "Access forbidden"
        case .notFound:
            return "Resource not found"
        case .serverError(let code):
            return "Server error with code: \(code)"
        case .unknown(let error):
            return "Unknown error: \(error.localizedDescription)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .networkError:
            return "Please check your internet connection and try again."
        case .decodingError:
            return "There was an error processing the response. Please try again."
        case .noData:
            return "No data was received from the server."
        case .invalidURL:
            return "Please contact support if this error persists."
        case .unauthorized:
            return "Please log in again."
        case .forbidden:
            return "You don't have permission to access this resource."
        case .notFound:
            return "The requested resource was not found."
        case .serverError:
            return "Server is temporarily unavailable. Please try again later."
        case .unknown:
            return "An unexpected error occurred. Please try again."
        }
    }
}
