//
//  EmailVerificationView.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI
import Combine

struct EmailVerificationView: View {
    let email: String
    
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = EmailVerificationViewModel()
    
    @State private var code1 = ""
    @State private var code2 = ""
    @State private var code3 = ""
    @State private var code4 = ""
    @State private var code5 = ""
    @State private var code6 = ""
    
    @FocusState private var focusedField: CodeField?
    
    @State private var navigateToMain = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    enum CodeField {
        case code1, code2, code3, code4, code5, code6
    }
    
    var body: some View {
        ZStack {
            Color.surface
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 32) {
                    Spacer()
                        .frame(height: 40)
                    
                    // Email Icon
                    ZStack {
                        Circle()
                            .fill(Color.primary.opacity(0.1))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "envelope.fill")
                            .font(.system(size: 44))
                            .foregroundColor(.primary)
                    }
                    
                    // Header
                    VStack(spacing: 12) {
                        Text("Verify Your Email")
                            .font(.headline1)
                            .foregroundColor(.textPrimary)
                        
                        Text("We've sent a 6-digit code to")
                            .font(.bodyMedium)
                            .foregroundColor(.textSecondary)
                        
                        Text(email)
                            .font(.bodyMedium)
                            .foregroundColor(.primary)
                            .fontWeight(.semibold)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    
                    // Code Input
                    HStack(spacing: 12) {
                        CodeInputField(text: $code1, focusedField: $focusedField, field: .code1, nextField: .code2)
                        CodeInputField(text: $code2, focusedField: $focusedField, field: .code2, nextField: .code3, previousField: .code1)
                        CodeInputField(text: $code3, focusedField: $focusedField, field: .code3, nextField: .code4, previousField: .code2)
                        CodeInputField(text: $code4, focusedField: $focusedField, field: .code4, nextField: .code5, previousField: .code3)
                        CodeInputField(text: $code5, focusedField: $focusedField, field: .code5, nextField: .code6, previousField: .code4)
                        CodeInputField(text: $code6, focusedField: $focusedField, field: .code6, previousField: .code5)
                    }
                    .padding(.horizontal, 24)
                    
                    // Verify Button
                    VStack(spacing: 16) {
                        PrimaryButton(
                            title: "Verify Email",
                            isLoading: viewModel.isLoading
                        ) {
                            verifyEmail()
                        }
                        .disabled(!isCodeComplete)
                        .opacity(isCodeComplete ? 1.0 : 0.5)
                        
                        // Resend Code
                        HStack(spacing: 4) {
                            Text("Didn't receive the code?")
                                .font(.bodyMedium)
                                .foregroundColor(.textSecondary)
                            
                            Button(action: { resendCode() }) {
                                Text("Resend")
                                    .font(.labelMedium)
                                    .foregroundColor(.primary)
                                    .fontWeight(.semibold)
                            }
                            .disabled(viewModel.isLoading)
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
        .fullScreenCover(isPresented: $navigateToMain) {
            MainDashboardView()
        }
        .alert("Verification", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
        .onChange(of: viewModel.verificationSuccess) { success in
            if success {
                navigateToMain = true
            }
        }
        .onChange(of: viewModel.errorMessage) { error in
            if let error = error {
                alertMessage = error
                showAlert = true
                clearCode()
            }
        }
        .onChange(of: viewModel.resendSuccess) { success in
            if success {
                alertMessage = "Verification code resent successfully!"
                showAlert = true
            }
        }
        .onAppear {
            focusedField = .code1
        }
    }
    
    private var isCodeComplete: Bool {
        return !code1.isEmpty && !code2.isEmpty && !code3.isEmpty &&
               !code4.isEmpty && !code5.isEmpty && !code6.isEmpty
    }
    
    private var fullCode: String {
        return code1 + code2 + code3 + code4 + code5 + code6
    }
    
    private func verifyEmail() {
        Task {
            await viewModel.verifyEmail(email: email, code: fullCode)
        }
    }
    
    private func resendCode() {
        Task {
            await viewModel.resendVerification(email: email)
        }
    }
    
    private func clearCode() {
        code1 = ""
        code2 = ""
        code3 = ""
        code4 = ""
        code5 = ""
        code6 = ""
        focusedField = .code1
    }
}

// MARK: - Email Verification ViewModel
@MainActor
class EmailVerificationViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var verificationSuccess = false
    @Published var resendSuccess = false
    @Published var errorMessage: String?
    
    init() {
        self.isLoading = false
        self.verificationSuccess = false
        self.resendSuccess = false
        self.errorMessage = nil
    }
    
    func verifyEmail(email: String, code: String) async {
        isLoading = true
        errorMessage = nil
        
        let result = await AuthRepository.shared.verifyEmail(email: email, code: code)
        
        isLoading = false
        
        switch result {
        case .success(_):
            verificationSuccess = true
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }
    
    func resendVerification(email: String) async {
        isLoading = true
        errorMessage = nil
        resendSuccess = false
        
        let result = await AuthRepository.shared.resendVerification(email: email)
        
        isLoading = false
        
        switch result {
        case .success(_):
            resendSuccess = true
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        EmailVerificationView(email: "test@example.com")
    }
}
