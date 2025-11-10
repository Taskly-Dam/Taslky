//
//  ProfileView.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI
import Combine

struct ProfileView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = ProfileViewModel()
    
    @State private var fullName = ""
    @State private var phone = ""
    @State private var isEditing = false
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.surface
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header with gradient
                        ZStack {
                            LinearGradient.headerGradient
                                .frame(height: 200)
                                .cornerRadius(30, corners: [.bottomLeft, .bottomRight])
                            
                            VStack(spacing: 16) {
                                // Profile Picture
                                ZStack {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 100, height: 100)
                                        .shadow(color: Color.black.opacity(0.1), radius: 10)
                                    
                                    Text(getInitials())
                                        .font(.system(size: 36, weight: .bold))
                                        .foregroundColor(.primary)
                                }
                                
                                VStack(spacing: 4) {
                                    Text(viewModel.user?.fullName ?? "User")
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                    
                                    Text(viewModel.user?.email ?? "")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.white.opacity(0.9))
                                }
                            }
                            .padding(.top, 40)
                        }
                        
                        // Profile Info
                        VStack(spacing: 20) {
                            // Full Name
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Full Name")
                                    .font(.labelMedium)
                                    .foregroundColor(.textSecondary)
                                
                                if isEditing {
                                    CustomTextField(
                                        placeholder: "Full Name",
                                        text: $fullName,
                                        icon: "person.fill"
                                    )
                                } else {
                                    HStack {
                                        Image(systemName: "person.fill")
                                            .foregroundColor(.textHint)
                                            .frame(width: 20)
                                        
                                        Text(viewModel.user?.fullName ?? "")
                                            .font(.bodyMedium)
                                            .foregroundColor(.textPrimary)
                                        
                                        Spacer()
                                    }
                                    .padding()
                                    .background(Color.inputBackground)
                                    .cornerRadius(12)
                                }
                            }
                            
                            // Email (Read-only)
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Email")
                                    .font(.labelMedium)
                                    .foregroundColor(.textSecondary)
                                
                                HStack {
                                    Image(systemName: "envelope.fill")
                                        .foregroundColor(.textHint)
                                        .frame(width: 20)
                                    
                                    Text(viewModel.user?.email ?? "")
                                        .font(.bodyMedium)
                                        .foregroundColor(.textPrimary)
                                    
                                    Spacer()
                                    
                                    if viewModel.user?.isEmailVerified == true {
                                        HStack(spacing: 4) {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.caption)
                                            Text("Verified")
                                                .font(.caption)
                                        }
                                        .foregroundColor(.success)
                                    }
                                }
                                .padding()
                                .background(Color.inputBackground)
                                .cornerRadius(12)
                            }
                            
                            // Phone
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Phone")
                                    .font(.labelMedium)
                                    .foregroundColor(.textSecondary)
                                
                                if isEditing {
                                    PhoneTextField(
                                        placeholder: "Phone Number",
                                        text: $phone
                                    )
                                } else {
                                    HStack {
                                        Image(systemName: "phone.fill")
                                            .foregroundColor(.textHint)
                                            .frame(width: 20)
                                        
                                        Text(viewModel.user?.phone ?? "")
                                            .font(.bodyMedium)
                                            .foregroundColor(.textPrimary)
                                        
                                        Spacer()
                                    }
                                    .padding()
                                    .background(Color.inputBackground)
                                    .cornerRadius(12)
                                }
                            }
                            
                            // Role
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Role")
                                    .font(.labelMedium)
                                    .foregroundColor(.textSecondary)
                                
                                HStack {
                                    Image(systemName: getRoleIcon())
                                        .foregroundColor(.textHint)
                                        .frame(width: 20)
                                    
                                    Text(viewModel.user?.role.capitalized ?? "")
                                        .font(.bodyMedium)
                                        .foregroundColor(.textPrimary)
                                    
                                    Spacer()
                                }
                                .padding()
                                .background(Color.inputBackground)
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        // Action Buttons
                        VStack(spacing: 12) {
                            if isEditing {
                                PrimaryButton(
                                    title: "Save Changes",
                                    isLoading: viewModel.isLoading
                                ) {
                                    saveProfile()
                                }
                                
                                SecondaryButton(title: "Cancel") {
                                    cancelEditing()
                                }
                            } else {
                                PrimaryButton(title: "Edit Profile") {
                                    startEditing()
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        Spacer()
                            .frame(height: 40)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.primary)
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    Text("Profile")
                        .font(.headline3)
                        .foregroundColor(.textPrimary)
                }
            }
            .alert("Profile", isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
            .onChange(of: viewModel.updateSuccess) { success in
                if success {
                    alertMessage = "Profile updated successfully!"
                    showAlert = true
                    isEditing = false
                }
            }
            .onChange(of: viewModel.errorMessage) { error in
                if let error = error {
                    alertMessage = error
                    showAlert = true
                }
            }
            .onAppear {
                viewModel.loadUser()
                fullName = viewModel.user?.fullName ?? ""
                phone = viewModel.user?.phone ?? ""
            }
        }
    }
    
    private func getInitials() -> String {
        let name = viewModel.user?.fullName ?? "U"
        let components = name.components(separatedBy: " ")
        return components.compactMap { $0.first?.uppercased() }.prefix(2).joined()
    }
    
    private func getRoleIcon() -> String {
        switch viewModel.user?.role.lowercased() {
        case "worker": return "hammer.fill"
        case "admin": return "crown.fill"
        default: return "person.fill"
        }
    }
    
    private func startEditing() {
        isEditing = true
        fullName = viewModel.user?.fullName ?? ""
        phone = viewModel.user?.phone ?? ""
    }
    
    private func cancelEditing() {
        isEditing = false
        fullName = viewModel.user?.fullName ?? ""
        phone = viewModel.user?.phone ?? ""
    }
    
    private func saveProfile() {
        Task {
            await viewModel.updateProfile(fullName: fullName, phone: phone)
        }
    }
}

// MARK: - Profile ViewModel
@MainActor
class ProfileViewModel: ObservableObject {
    @Published var user: User?
    @Published var isLoading = false
    @Published var updateSuccess = false
    @Published var errorMessage: String?
    
    init() {
        self.user = nil
        self.isLoading = false
        self.updateSuccess = false
        self.errorMessage = nil
    }
    
    func loadUser() {
        user = AuthRepository.shared.getCurrentUser()
    }
    
    func updateProfile(fullName: String, phone: String) async {
        isLoading = true
        errorMessage = nil
        updateSuccess = false
        
        let result = await AuthRepository.shared.updateProfile(
            fullName: fullName,
            phone: phone,
            profilePicture: nil
        )
        
        isLoading = false
        
        switch result {
        case .success(let updatedUser):
            user = updatedUser
            updateSuccess = true
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - Corner Radius Extension
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

#Preview {
    ProfileView()
}
