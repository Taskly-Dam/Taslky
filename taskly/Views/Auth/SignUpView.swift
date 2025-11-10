//
//  SignUpView.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI
import Combine

struct SignUpView: View {
    let selectedRole: UserRole
    
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = SignUpViewModel()
    
    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var phone = ""
    @State private var agreeToTerms = false
    
    @State private var fullNameError: String?
    @State private var emailError: String?
    @State private var passwordError: String?
    @State private var phoneError: String?
    
    @State private var navigateToVerification = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        ZStack {
            Color.surface
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Create Account")
                            .font(.headline1)
                            .foregroundColor(.textPrimary)
                        
                        Text("Sign up as \(selectedRole.title)")
                            .font(.bodyMedium)
                            .foregroundColor(.textSecondary)
                    }
                    .padding(.top, 20)
                    
                    // Form
                    VStack(spacing: 20) {
                        CustomTextField(
                            placeholder: "Full Name",
                            text: $fullName,
                            icon: "person.fill",
                            errorMessage: fullNameError
                        )
                        .onChange(of: fullName) { _ in
                            fullNameError = ValidationUtils.validateName(fullName)
                        }
                        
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
                        
                        PhoneTextField(
                            placeholder: "Phone Number",
                            text: $phone,
                            errorMessage: phoneError
                        )
                        .onChange(of: phone) { _ in
                            phoneError = ValidationUtils.validatePhone(phone)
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
                        
                        // Password Strength Indicator
                        if !password.isEmpty {
                            PasswordStrengthView(password: password)
                        }
                        
                        // Terms and Conditions
                        HStack(spacing: 12) {
                            Button(action: { agreeToTerms.toggle() }) {
                                Image(systemName: agreeToTerms ? "checkmark.square.fill" : "square")
                                    .font(.system(size: 24))
                                    .foregroundColor(agreeToTerms ? .primary : .textHint)
                            }
                            
                            HStack(spacing: 4) {
                                Text("I agree to the")
                                    .font(.bodySmall)
                                    .foregroundColor(.textSecondary)
                                
                                Button(action: {}) {
                                    Text("Terms & Conditions")
                                        .font(.bodySmall)
                                        .foregroundColor(.primary)
                                        .fontWeight(.semibold)
                                }
                            }
                            
                            Spacer()
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Sign Up Button
                    VStack(spacing: 16) {
                        PrimaryButton(
                            title: "Sign Up",
                            isLoading: viewModel.isLoading
                        ) {
                            signUp()
                        }
                        .disabled(!isFormValid)
                        .opacity(isFormValid ? 1.0 : 0.5)
                        
                        HStack(spacing: 4) {
                            Text("Already have an account?")
                                .font(.bodyMedium)
                                .foregroundColor(.textSecondary)
                            
                            Button(action: { dismiss() }) {
                                Text("Sign In")
                                    .font(.labelMedium)
                                    .foregroundColor(.primary)
                                    .fontWeight(.semibold)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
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
            EmailVerificationView(email: email)
        }
        .alert("Sign Up", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
        .onChange(of: viewModel.registrationSuccess) { success in
            if success {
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
        return fullNameError == nil &&
               emailError == nil &&
               passwordError == nil &&
               phoneError == nil &&
               !fullName.isEmpty &&
               !email.isEmpty &&
               !password.isEmpty &&
               !phone.isEmpty &&
               agreeToTerms
    }
    
    private func signUp() {
        Task {
            await viewModel.register(
                fullName: fullName,
                email: email,
                password: password,
                phone: phone,
                role: selectedRole.apiValue
            )
        }
    }
}

// MARK: - Password Strength View
struct PasswordStrengthView: View {
    let password: String
    
    var strength: PasswordStrength {
        ValidationUtils.getPasswordStrength(password)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { index in
                    Rectangle()
                        .fill(index < Int(strength.progress * 3) ? strength.color : Color.inputBorder)
                        .frame(height: 4)
                        .cornerRadius(2)
                }
            }
            
            if strength != .none {
                Text("Password strength: \(strength.text)")
                    .font(.caption)
                    .foregroundColor(strength.color)
            }
        }
    }
}

// MARK: - Sign Up ViewModel
@MainActor
class SignUpViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var registrationSuccess = false
    @Published var errorMessage: String?
    
    init() {
        self.isLoading = false
        self.registrationSuccess = false
        self.errorMessage = nil
    }
    
    func register(fullName: String, email: String, password: String, phone: String, role: String) async {
        isLoading = true
        errorMessage = nil
        
        let result = await AuthRepository.shared.register(
            fullName: fullName,
            email: email,
            password: password,
            phone: phone,
            role: role
        )
        
        isLoading = false
        
        switch result {
        case .success(_):
            registrationSuccess = true
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        SignUpView(selectedRole: .customer)
    }
}
