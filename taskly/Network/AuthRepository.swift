//
//  AuthRepository.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import Foundation

class AuthRepository {
    static let shared = AuthRepository()
    private let apiClient = APIClient.shared
    
    private init() {}
    
    // MARK: - Register
    func register(
        fullName: String,
        email: String,
        password: String,
        phone: String,
        role: String
    ) async -> NetworkResult<RegistrationResponse> {
        let request = RegisterRequest(
            fullName: fullName,
            email: email,
            password: password,
            phone: phone,
            role: role
        )
        
        do {
            let response: ApiResponse<RegistrationResponse> = try await apiClient.request(
                endpoint: "/auth/register",
                method: "POST",
                body: request
            )
            
            if response.success, let data = response.data {
                return .success(data)
            } else {
                return .failure(.serverError(response.message))
            }
        } catch let error as NetworkError {
            return .failure(error)
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - Verify Email
    func verifyEmail(email: String, code: String) async -> NetworkResult<AuthResponse> {
        let request = VerifyEmailRequest(email: email, code: code)
        
        do {
            let response: ApiResponse<AuthResponse> = try await apiClient.request(
                endpoint: "/auth/verify-email",
                method: "POST",
                body: request
            )
            
            if response.success, let data = response.data {
                // Save token and user
                TokenManager.shared.saveToken(data.token)
                TokenManager.shared.saveUser(data.user)
                return .success(data)
            } else {
                return .failure(.serverError(response.message))
            }
        } catch let error as NetworkError {
            return .failure(error)
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - Resend Verification
    func resendVerification(email: String) async -> NetworkResult<String> {
        let request = ResendVerificationRequest(email: email)
        
        do {
            let response: ApiResponse<String> = try await apiClient.request(
                endpoint: "/auth/resend-verification",
                method: "POST",
                body: request
            )
            
            if response.success {
                return .success(response.message)
            } else {
                return .failure(.serverError(response.message))
            }
        } catch let error as NetworkError {
            return .failure(error)
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - Login
    func login(email: String, password: String) async -> NetworkResult<AuthResponse> {
        let request = LoginRequest(email: email, password: password)
        
        do {
            let response: ApiResponse<AuthResponse> = try await apiClient.request(
                endpoint: "/auth/login",
                method: "POST",
                body: request
            )
            
            if response.success, let data = response.data {
                // Save token and user
                TokenManager.shared.saveToken(data.token)
                TokenManager.shared.saveUser(data.user)
                return .success(data)
            } else {
                return .failure(.serverError(response.message))
            }
        } catch let error as NetworkError {
            return .failure(error)
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - Forgot Password
    func sendPasswordResetCode(email: String) async -> NetworkResult<String> {
        let request = ForgotPasswordRequest(email: email)
        
        do {
            let response: ApiResponse<String> = try await apiClient.request(
                endpoint: "/auth/send-password-reset-code",
                method: "POST",
                body: request
            )
            
            if response.success {
                return .success(response.message)
            } else {
                return .failure(.serverError(response.message))
            }
        } catch let error as NetworkError {
            return .failure(error)
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - Verify Password Reset Code
    func verifyPasswordResetCode(email: String, code: String) async -> NetworkResult<String> {
        let request = VerifyPasswordResetRequest(email: email, code: code)
        
        do {
            let response: ApiResponse<PasswordResetVerificationResponse> = try await apiClient.request(
                endpoint: "/auth/verify-password-reset-code",
                method: "POST",
                body: request
            )
            
            if response.success, let data = response.data {
                // Store the reset token for later use
                return .success(data.resetToken)
            } else {
                return .failure(.serverError(response.message))
            }
        } catch let error as NetworkError {
            return .failure(error)
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - Reset Password
    func resetPassword(email: String, code: String, newPassword: String) async -> NetworkResult<String> {
        let request = ResetPasswordRequest(email: email, code: code, newPassword: newPassword)
        
        do {
            let response: ApiResponse<String> = try await apiClient.request(
                endpoint: "/auth/reset-password-with-code",
                method: "POST",
                body: request
            )
            
            if response.success {
                return .success(response.message)
            } else {
                return .failure(.serverError(response.message))
            }
        } catch let error as NetworkError {
            return .failure(error)
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - Get Profile
    func getProfile() async -> NetworkResult<User> {
        do {
            let response: ApiResponse<User> = try await apiClient.request(
                endpoint: "/auth/profile",
                method: "GET",
                requiresAuth: true
            )
            
            if response.success, let data = response.data {
                TokenManager.shared.saveUser(data)
                return .success(data)
            } else {
                return .failure(.serverError(response.message))
            }
        } catch let error as NetworkError {
            return .failure(error)
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - Update Profile
    func updateProfile(fullName: String?, phone: String?, profilePicture: String?) async -> NetworkResult<User> {
        let request = UpdateProfileRequest(
            fullName: fullName,
            phone: phone,
            profilePicture: profilePicture
        )
        
        do {
            let response: ApiResponse<User> = try await apiClient.request(
                endpoint: "/auth/profile",
                method: "PUT",
                body: request,
                requiresAuth: true
            )
            
            if response.success, let data = response.data {
                TokenManager.shared.saveUser(data)
                return .success(data)
            } else {
                return .failure(.serverError(response.message))
            }
        } catch let error as NetworkError {
            return .failure(error)
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - Google Sign-In
    func googleAuth(idToken: String, role: String?) async -> NetworkResult<AuthResponse> {
        // Convert role to lowercase for backend compatibility
        let normalizedRole = role?.lowercased()
        let request = GoogleAuthRequest(idToken: idToken, role: normalizedRole)
        
        do {
            let response: ApiResponse<AuthResponse> = try await apiClient.request(
                endpoint: "/auth/google/mobile",
                method: "POST",
                body: request
            )
            
            if response.success, let data = response.data {
                // Save token and user
                TokenManager.shared.saveToken(data.token)
                TokenManager.shared.saveUser(data.user)
                return .success(data)
            } else {
                return .failure(.serverError(response.message))
            }
        } catch let error as NetworkError {
            return .failure(error)
        } catch {
            return .failure(.networkError(error))
        }
    }
    
    // MARK: - Logout
    func logout() {
        TokenManager.shared.clearAuthData()
        // Also sign out from Google
        GoogleAuthManager.shared.signOut()
    }
    
    // MARK: - Check if logged in
    func isLoggedIn() -> Bool {
        return TokenManager.shared.isLoggedIn()
    }
    
    // MARK: - Get current user
    func getCurrentUser() -> User? {
        return TokenManager.shared.getUser()
    }
}
