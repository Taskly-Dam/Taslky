//
//  GoogleAuthManager.swift
//  taskly
//
//  Created by Cascade on 9/11/2025.
//

import Foundation
import GoogleSignIn

/// Manager class for Google Sign-In authentication
/// Handles all Google OAuth operations for iOS
class GoogleAuthManager {
    static let shared = GoogleAuthManager()
    
    // iOS Client ID from plist file (for Google Sign-In UI)
    private let iOSClientID = "593412304385-id9ipvkcmskbitnnnngjf1mtl7dgtad0.apps.googleusercontent.com"
    
    // Web Client ID from client_secret.json (sent to backend for verification)
    private let webClientID = "593412304385-nro5tu0jugeb2i87gok9d4cm47alet10.apps.googleusercontent.com"
    
    private init() {
        // Configure Google Sign-In with iOS Client ID
        let config = GIDConfiguration(clientID: iOSClientID, serverClientID: webClientID)
        GIDSignIn.sharedInstance.configuration = config
        print("GoogleAuthManager initialized with iOS client ID: \(String(iOSClientID.prefix(20)))...")
    }
    
    /// Sign in with Google
    /// - Parameters:
    ///   - presentingViewController: The view controller to present the sign-in UI
    ///   - completion: Callback with the result (ID token or error)
    func signIn(presentingViewController: UIViewController, completion: @escaping (Result<String, Error>) -> Void) {
        print("GoogleAuthManager: Starting Google Sign-In flow")
        
        GIDSignIn.sharedInstance.signIn(withPresenting: presentingViewController) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                print("GoogleAuthManager: Sign-in failed with error: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else {
                print("GoogleAuthManager: Failed to get ID token")
                let error = NSError(domain: "GoogleAuthManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to get ID token"])
                completion(.failure(error))
                return
            }
            
            print("GoogleAuthManager: Sign-in successful, got ID token")
            print("GoogleAuthManager: User email: \(user.profile?.email ?? "unknown")")
            completion(.success(idToken))
        }
    }
    
    /// Sign out from Google
    func signOut() {
        print("GoogleAuthManager: Signing out user")
        GIDSignIn.sharedInstance.signOut()
    }
    
    /// Restore previous sign-in if available
    /// - Parameter completion: Callback with the result
    func restorePreviousSignIn(completion: @escaping (Result<String, Error>) -> Void) {
        print("GoogleAuthManager: Attempting to restore previous sign-in")
        
        GIDSignIn.sharedInstance.restorePreviousSignIn { [weak self] user, error in
            guard let self = self else { return }
            
            if let error = error {
                print("GoogleAuthManager: No previous sign-in found: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            guard let user = user,
                  let idToken = user.idToken?.tokenString else {
                print("GoogleAuthManager: Failed to get ID token from restored session")
                let error = NSError(domain: "GoogleAuthManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to get ID token"])
                completion(.failure(error))
                return
            }
            
            print("GoogleAuthManager: Previous sign-in restored successfully")
            completion(.success(idToken))
        }
    }
    
    /// Handle the URL callback from Google Sign-In
    /// - Parameter url: The URL to handle
    /// - Returns: True if the URL was handled
    func handle(url: URL) -> Bool {
        return GIDSignIn.sharedInstance.handle(url)
    }
    
    /// Check if user is currently signed in
    var isSignedIn: Bool {
        return GIDSignIn.sharedInstance.currentUser != nil
    }
    
    /// Get current user's email
    var currentUserEmail: String? {
        return GIDSignIn.sharedInstance.currentUser?.profile?.email
    }
}

/// Result type for Google Sign-In operations
enum GoogleSignInResult {
    case success(idToken: String)
    case failure(error: Error)
    case cancelled
}
