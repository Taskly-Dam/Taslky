//
//  ForgotPasswordView.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI
import Combine

struct ForgotPasswordView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = ForgotPasswordViewModel()
    
    @State private var email = ""
    @State private var emailError: String?
    
    @State private var navigateToVerification = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        ZStack {
            Color.surface
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 32) {
                    Spacer()
                        .frame(height: 40)
                    
                    // Lock Icon
                    ZStack {
                        Circle()
                            .fill(Color.warning.opacity(0.1))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "lock.rotation")
                            .font(.system(size: 44))
                            .foregroundColor(.warning)
                    }
                    
                    // Header
                    VStack(spacing: 12) {
                        Text("Forgot Password?")
                            .font(.headline1)
                            .foregroundColor(.textPrimary)
                        
                        Text("Enter your email address and we'll send you a code to reset your password")
                            .font(.bodyMedium)
                            .foregroundColor(.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 24)
                    
                    // Email Input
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
                    }
                    .padding(.horizontal, 24)
                    
                    // Send Code Button
                    VStack(spacing: 16) {
                        PrimaryButton(
                            title: "Send Reset Code",
                            isLoading: viewModel.isLoading
                        ) {
                            sendResetCode()
                        }
                        .disabled(!isFormValid)
                        .opacity(isFormValid ? 1.0 : 0.5)
                        
                        Button(action: { dismiss() }) {
                            Text("Back to Sign In")
                                .font(.labelMedium)
                                .foregroundColor(.primary)
                                .fontWeight(.semibold)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer()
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
        .navigationDestination(isPresented: $navigateToVerification) {
            PasswordResetVerificationView(email: email)
        }
        .alert("Reset Password", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
        .onChange(of: viewModel.codeSent) { sent in
            if sent {
                navigateToVerification = true
            }
        }
        .onChange(of: viewModel.errorMessage) { error in
            if let error = error {
                alertMessage = error
                showAlert = true
            }
        }
    }
    
    private var isFormValid: Bool {
        return emailError == nil && !email.isEmpty
    }
    
    private func sendResetCode() {
        Task {
            await viewModel.sendResetCode(email: email)
        }
    }
}

// MARK: - Forgot Password ViewModel
@MainActor
class ForgotPasswordViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var codeSent = false
    @Published var errorMessage: String?
    
    init() {
        self.isLoading = false
        self.codeSent = false
        self.errorMessage = nil
    }
    
    func sendResetCode(email: String) async {
        isLoading = true
        errorMessage = nil
        
        let result = await AuthRepository.shared.sendPasswordResetCode(email: email)
        
        isLoading = false
        
        switch result {
        case .success(_):
            codeSent = true
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        ForgotPasswordView()
    }
}
