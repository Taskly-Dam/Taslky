//
//  SignInView.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI
import Combine
import GoogleSignIn

struct SignInView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = SignInViewModel()
    
    @State private var email = ""
    @State private var password = ""
    @State private var rememberMe = false
    
    @State private var emailError: String?
    @State private var passwordError: String?
    
    @State private var navigateToMain = false
    @State private var navigateToForgotPassword = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var userRole: String? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.surface
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        Spacer()
                            .frame(height: 40)
                        
                        // Logo
                        Image("TasklyLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 120)
                        
                        // Header
                        VStack(spacing: 8) {
                            Text("Welcome Back")
                                .font(.headline1)
                                .foregroundColor(.textPrimary)
                            
                            Text("Sign in to continue")
                                .font(.bodyMedium)
                                .foregroundColor(.textSecondary)
                        }
                        
                        // Form
                        VStack(spacing: 20) {
                            CustomTextField(
                                placeholder: "Email",
                                text: $email,
                                icon: "envelope.fill",
                                keyboardType: .emailAddress,
                                errorMessage: emailError
                            )
                            .onChange(of: email) { _ in
                                emailError = ValidationUtils.validateEmail(email)
                            }
                            
                            CustomTextField(
                                placeholder: "Password",
                                text: $password,
                                icon: "lock.fill",
                                isSecure: true,
                                errorMessage: passwordError
                            )
                            .onChange(of: password) { _ in
                                passwordError = ValidationUtils.validatePassword(password)
                            }
                            
                            // Remember Me & Forgot Password
                            HStack {
                                Button(action: { rememberMe.toggle() }) {
                                    HStack(spacing: 8) {
                                        Image(systemName: rememberMe ? "checkmark.square.fill" : "square")
                                            .font(.system(size: 20))
                                            .foregroundColor(rememberMe ? .primary : .textHint)
                                        
                                        Text("Remember me")
                                            .font(.bodySmall)
                                            .foregroundColor(.textSecondary)
                                    }
                                }
                                
                                Spacer()
                                
                                Button(action: { navigateToForgotPassword = true }) {
                                    Text("Forgot Password?")
                                        .font(.bodySmall)
                                        .foregroundColor(.primary)
                                        .fontWeight(.semibold)
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        // Sign In Button
                        VStack(spacing: 16) {
                            PrimaryButton(
                                title: "Sign In",
                                isLoading: viewModel.isLoading && !viewModel.isGoogleLoading
                            ) {
                                signIn()
                            }
                            .disabled(!isFormValid)
                            .opacity(isFormValid ? 1.0 : 0.5)
                            
                            // OR Divider
                            HStack(spacing: 16) {
                                Rectangle()
                                    .fill(Color.textHint.opacity(0.3))
                                    .frame(height: 1)
                                
                                Text("OR")
                                    .font(.bodySmall)
                                    .foregroundColor(.textSecondary)
                                
                                Rectangle()
                                    .fill(Color.textHint.opacity(0.3))
                                    .frame(height: 1)
                            }
                            .padding(.vertical, 8)
                            
                            // Google Sign-In Button
                            GoogleSignInButton(
                                isLoading: viewModel.isGoogleLoading
                            ) {
                                signInWithGoogle()
                            }
                            
                            HStack(spacing: 4) {
                                Text("Don't have an account?")
                                    .font(.bodyMedium)
                                    .foregroundColor(.textSecondary)
                                
                                Button(action: { dismiss() }) {
                                    Text("Sign Up")
                                        .font(.labelMedium)
                                        .foregroundColor(.primary)
                                        .fontWeight(.semibold)
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        Spacer()
                            .frame(height: 40)
                    }
                }
            }
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Back")
                                .font(.bodyMedium)
                        }
                        .foregroundColor(.primary)
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToForgotPassword) {
                ForgotPasswordView()
            }
            .fullScreenCover(isPresented: $navigateToMain) {
                MainDashboardView()
            }
            .alert("Sign In", isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
            .onChange(of: viewModel.loginSuccess) { success in
                if success {
                    navigateToMain = true
                }
            }
            .onChange(of: viewModel.errorMessage) { error in
                if let error = error {
                    alertMessage = error
                    showAlert = true
                }
            }
        }
    }
    
    private var isFormValid: Bool {
        return emailError == nil &&
               passwordError == nil &&
               !email.isEmpty &&
               !password.isEmpty
    }
    
    private func signIn() {
        Task {
            await viewModel.login(email: email, password: password)
        }
    }
    
    private func signInWithGoogle() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            alertMessage = "Unable to present Google Sign-In"
            showAlert = true
            return
        }
        
        Task {
            await viewModel.signInWithGoogle(presentingViewController: rootViewController, role: userRole)
        }
    }
}

// MARK: - Google Sign-In Button
struct GoogleSignInButton: View {
    let isLoading: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .textPrimary))
                        .scaleEffect(0.8)
                } else {
                    // Google "G" logo
                    Image(systemName: "globe")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.textPrimary)
                }
                
                Text("Continue with Google")
                    .font(.labelLarge)
                    .foregroundColor(.textPrimary)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.textHint.opacity(0.3), lineWidth: 1.5)
            )
            .cornerRadius(16)
        }
        .disabled(isLoading)
        .opacity(isLoading ? 0.7 : 1.0)
    }
}

// MARK: - Sign In ViewModel
@MainActor
class SignInViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var isGoogleLoading = false
    @Published var loginSuccess = false
    @Published var errorMessage: String?
    
    init() {
        self.isLoading = false
        self.isGoogleLoading = false
        self.loginSuccess = false
        self.errorMessage = nil
    }
    
    func login(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        let result = await AuthRepository.shared.login(email: email, password: password)
        
        isLoading = false
        
        switch result {
        case .success(_):
            loginSuccess = true
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }
    
    func signInWithGoogle(presentingViewController: UIViewController, role: String?) async {
        isGoogleLoading = true
        errorMessage = nil
        
        // Use GoogleAuthManager to sign in
        GoogleAuthManager.shared.signIn(presentingViewController: presentingViewController) { [weak self] result in
            guard let self = self else { return }
            
            Task { @MainActor in
                switch result {
                case .success(let idToken):
                    print("SignInViewModel: Got ID token, authenticating with backend")
                    // Authenticate with backend
                    let authResult = await AuthRepository.shared.googleAuth(idToken: idToken, role: role)
                    
                    self.isGoogleLoading = false
                    
                    switch authResult {
                    case .success(_):
                        print("SignInViewModel: Google Sign-In successful")
                        self.loginSuccess = true
                    case .failure(let error):
                        print("SignInViewModel: Backend auth failed: \(error.localizedDescription)")
                        self.errorMessage = error.localizedDescription
                    }
                    
                case .failure(let error):
                    print("SignInViewModel: Google Sign-In failed: \(error.localizedDescription)")
                    self.isGoogleLoading = false
                    self.errorMessage = "Google Sign-In failed: \(error.localizedDescription)"
                }
            }
        }
    }
}

#Preview {
    SignInView()
}
