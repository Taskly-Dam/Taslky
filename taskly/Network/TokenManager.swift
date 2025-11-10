//
//  TokenManager.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import Foundation

class TokenManager {
    static let shared = TokenManager()
    
    private let tokenKey = "auth_token"
    private let userKey = "current_user"
    
    private init() {}
    
    // MARK: - Token Management
    func saveToken(_ token: String) {
        UserDefaults.standard.set(token, forKey: tokenKey)
    }
    
    func getToken() -> String? {
        return UserDefaults.standard.string(forKey: tokenKey)
    }
    
    func clearToken() {
        UserDefaults.standard.removeObject(forKey: tokenKey)
    }
    
    // MARK: - User Management
    func saveUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: userKey)
        }
    }
    
    func getUser() -> User? {
        guard let data = UserDefaults.standard.data(forKey: userKey) else {
            return nil
        }
        return try? JSONDecoder().decode(User.self, from: data)
    }
    
    func clearUser() {
        UserDefaults.standard.removeObject(forKey: userKey)
    }
    
    // MARK: - Auth State
    func isLoggedIn() -> Bool {
        return getToken() != nil && getUser() != nil
    }
    
    func clearAuthData() {
        clearToken()
        clearUser()
    }
}
