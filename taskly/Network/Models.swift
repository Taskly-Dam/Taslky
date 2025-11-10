//
//  Models.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import Foundation

// MARK: - API Response Wrapper
struct ApiResponse<T: Codable>: Codable {
    let success: Bool
    let message: String
    let data: T?
    let error: String?
}

// MARK: - User Model
struct User: Codable, Identifiable {
    let id: String
    let fullName: String
    let email: String
    let phone: String?  // Optional - Google Sign-In users may not have phone
    let role: String
    let isActive: Bool?
    let isEmailVerified: Bool?
    let profilePicture: String?
    let createdAt: String?
    let updatedAt: String?
    let lastLoginAt: String?
    let authProvider: String?  // "local", "google", "facebook"
    
    enum CodingKeys: String, CodingKey {
        case id  // Backend sends "id", not "_id"
        case fullName, email, phone, role, isActive, isEmailVerified
        case profilePicture, createdAt, updatedAt, lastLoginAt, authProvider
    }
}

// MARK: - Auth Response
struct AuthResponse: Codable {
    let user: User
    let token: String
}

// MARK: - Registration Response
struct RegistrationResponse: Codable {
    let message: String
    let email: String
}

// MARK: - Request Models
struct RegisterRequest: Codable {
    let fullName: String
    let email: String
    let password: String
    let phone: String
    let role: String
}

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct VerifyEmailRequest: Codable {
    let email: String
    let code: String
}

struct ResendVerificationRequest: Codable {
    let email: String
}

struct ForgotPasswordRequest: Codable {
    let email: String
}

struct VerifyPasswordResetRequest: Codable {
    let email: String
    let code: String
}

struct ResetPasswordRequest: Codable {
    let email: String
    let code: String
    let newPassword: String
}

struct PasswordResetVerificationResponse: Codable {
    let resetToken: String
}

struct UpdateProfileRequest: Codable {
    let fullName: String?
    let phone: String?
    let profilePicture: String?
}

struct GoogleAuthRequest: Codable {
    let idToken: String
    let role: String?
}

// MARK: - Network Result
enum NetworkResult<T> {
    case success(T)
    case failure(NetworkError)
}

// MARK: - Network Error
enum NetworkError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case serverError(String)
    case unauthorized
    case networkError(Error)
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received from server"
        case .decodingError:
            return "Failed to decode response"
        case .serverError(let message):
            return message
        case .unauthorized:
            return "Unauthorized. Please login again."
        case .networkError(let error):
            return error.localizedDescription
        case .unknown:
            return "An unknown error occurred"
        }
    }
}
