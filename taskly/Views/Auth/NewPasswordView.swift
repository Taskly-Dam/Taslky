//
//  NewPasswordView.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI
import Combine

struct NewPasswordView: View {
    let email: String
    let code: String
    
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = NewPasswordViewModel()
    
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    
    @State private var newPasswordError: String?
    @State private var confirmPasswordError: String?
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var alertTitle = "Reset Password"
    
    var body: some View {
        ZStack {
            Color.surface
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 32) {
                    Spacer()
                        .frame(height: 40)
                    
                    // Key Icon
                    ZStack {
                        Circle()
                            .fill(Color.success.opacity(0.1))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "key.fill")
                            .font(.system(size: 44))
                            .foregroundColor(.success)
                    }
                    
                    // Header
                    VStack(spacing: 12) {
                        Text("Create New Password")
                            .font(.headline1)
                            .foregroundColor(.textPrimary)
                        
                        Text("Your new password must be different from previously used passwords")
                            .font(.bodyMedium)
                            .foregroundColor(.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 24)
                    
                    // Form
                    VStack(spacing: 20) {
                        CustomTextField(
                            placeholder: "New Password",
                            text: $newPassword,
                            icon: "lock.fill",
                            isSecure: true,
                            errorMessage: newPasswordError
                        )
                        .onChange(of: newPassword) { _ in
                            newPasswordError = ValidationUtils.validatePassword(newPassword)
                            validateConfirmPassword()
                        }
                        
                        // Password Strength Indicator
                        if !newPassword.isEmpty {
                            PasswordStrengthView(password: newPassword)
                        }
                        
                        CustomTextField(
                            placeholder: "Confirm Password",
                            text: $confirmPassword,
                            icon: "lock.fill",
                            isSecure: true,
                            errorMessage: confirmPasswordError
                        )
                        .onChange(of: confirmPassword) { _ in
                            validateConfirmPassword()
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Reset Button
                    PrimaryButton(
                        title: "Reset Password",
                        isLoading: viewModel.isLoading
                    ) {
                        resetPassword()
                    }
                    .disabled(!isFormValid)
                    .opacity(isFormValid ? 1.0 : 0.5)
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
        .alert(alertTitle, isPresented: $showAlert) {
            Button("Sign In", role: .cancel) {
                if viewModel.resetSuccess {
                    // Navigate back to sign in by dismissing all views
                    navigateBackToSignIn()
                }
            }
        } message: {
            Text(alertMessage)
        }
        .onChange(of: viewModel.resetSuccess) { success in
            if success {
                alertTitle = "Success! 🎉"
                alertMessage = "Your password has been reset successfully. You can now sign in with your new password."
                showAlert = true
            }
        }
        .onChange(of: viewModel.errorMessage) { error in
            if let error = error {
                alertTitle = "Error"
                alertMessage = error
                showAlert = true
            }
        }
    }
    
    private var isFormValid: Bool {
        return newPasswordError == nil &&
               confirmPasswordError == nil &&
               !newPassword.isEmpty &&
               !confirmPassword.isEmpty &&
               newPassword == confirmPassword
    }
    
    private func validateConfirmPassword() {
        if confirmPassword.isEmpty {
            confirmPasswordError = nil
        } else if newPassword != confirmPassword {
            confirmPasswordError = "Passwords do not match"
        } else {
            confirmPasswordError = nil
        }
    }
    
    private func resetPassword() {
        Task {
            await viewModel.resetPassword(email: email, code: code, newPassword: newPassword)
        }
    }
    
    private func navigateBackToSignIn() {
        // Dismiss this view (NewPasswordView)
        dismiss()
        
        // After a short delay, dismiss the verification view
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            // Find the hosting controller and pop to root
            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = scene.windows.first,
               let navController = findNavigationController(in: window.rootViewController) {
                navController.popToRootViewController(animated: true)
            }
        }
    }
    
    private func findNavigationController(in viewController: UIViewController?) -> UINavigationController? {
        if let nav = viewController as? UINavigationController {
            return nav
        }
        
        for child in viewController?.children ?? [] {
            if let nav = findNavigationController(in: child) {
                return nav
            }
        }
        
        if let presented = viewController?.presentedViewController {
            return findNavigationController(in: presented)
        }
        
        return nil
    }
}

// MARK: - New Password ViewModel
@MainActor
class NewPasswordViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var resetSuccess = false
    @Published var errorMessage: String?
    
    init() {
        self.isLoading = false
        self.resetSuccess = false
        self.errorMessage = nil
    }
    
    func resetPassword(email: String, code: String, newPassword: String) async {
        isLoading = true
        errorMessage = nil
        
        let result = await AuthRepository.shared.resetPassword(
            email: email,
            code: code,
            newPassword: newPassword
        )
        
        isLoading = false
        
        switch result {
        case .success(_):
            resetSuccess = true
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        NewPasswordView(email: "test@example.com", code: "123456")
    }
}
