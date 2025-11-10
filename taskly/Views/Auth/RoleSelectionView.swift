//
//  RoleSelectionView.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI

struct RoleSelectionView: View {
    @State private var selectedRole: UserRole?
    @State private var navigateToSignUp = false
    @State private var navigateToSignIn = false
    @State private var cardsAppear = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color.surface
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        Spacer()
                            .frame(height: 40)
                        
                        // Header
                        VStack(spacing: 12) {
                            Text("Welcome to Taskly")
                                .font(.headline1)
                                .foregroundColor(.textPrimary)
                            
                            Text("Choose your role to get started")
                                .font(.bodyMedium)
                                .foregroundColor(.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.horizontal, 24)
                        .opacity(cardsAppear ? 1 : 0)
                        .offset(y: cardsAppear ? 0 : -20)
                        
                        // Role Cards
                        VStack(spacing: 20) {
                            RoleCard(
                                role: .customer,
                                isSelected: selectedRole == .customer,
                                onTap: { selectedRole = .customer }
                            )
                            .offset(x: cardsAppear ? 0 : -50)
                            .opacity(cardsAppear ? 1 : 0)
                            
                            RoleCard(
                                role: .worker,
                                isSelected: selectedRole == .worker,
                                onTap: { selectedRole = .worker }
                            )
                            .offset(x: cardsAppear ? 0 : 50)
                            .opacity(cardsAppear ? 1 : 0)
                            
                            RoleCard(
                                role: .admin,
                                isSelected: selectedRole == .admin,
                                onTap: { selectedRole = .admin }
                            )
                            .offset(x: cardsAppear ? 0 : -50)
                            .opacity(cardsAppear ? 1 : 0)
                        }
                        .padding(.horizontal, 24)
                        
                        // Continue Button
                        VStack(spacing: 16) {
                            PrimaryButton(title: "Continue") {
                                navigateToSignUp = true
                            }
                            .disabled(selectedRole == nil)
                            .opacity(selectedRole == nil ? 0.5 : 1.0)
                            
                            HStack(spacing: 4) {
                                Text("Already have an account?")
                                    .font(.bodyMedium)
                                    .foregroundColor(.textSecondary)
                                
                                Button(action: { navigateToSignIn = true }) {
                                    Text("Sign In")
                                        .font(.labelMedium)
                                        .foregroundColor(.primary)
                                        .fontWeight(.semibold)
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        .opacity(cardsAppear ? 1 : 0)
                        
                        Spacer()
                            .frame(height: 40)
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToSignUp) {
                if let role = selectedRole {
                    SignUpView(selectedRole: role)
                }
            }
            .navigationDestination(isPresented: $navigateToSignIn) {
                SignInView()
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.6)) {
                    cardsAppear = true
                }
            }
        }
    }
}

// MARK: - Role Card
struct RoleCard: View {
    let role: UserRole
    let isSelected: Bool
    let onTap: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                onTap()
            }
        }) {
            HStack(spacing: 20) {
                // Icon
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: isSelected ? [Color.primary, Color.secondary] : [Color.inputBackground, Color.inputBackground],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 64, height: 64)
                    
                    Image(systemName: role.icon)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(isSelected ? .white : .textHint)
                }
                
                // Text
                VStack(alignment: .leading, spacing: 6) {
                    Text(role.title)
                        .font(.headline3)
                        .foregroundColor(.textPrimary)
                    
                    Text(role.description)
                        .font(.bodySmall)
                        .foregroundColor(.textSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Checkmark
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.primary)
                }
            }
            .padding(20)
            .background(Color.white)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? Color.primary : Color.clear, lineWidth: 2)
            )
            .shadow(color: isSelected ? Color.primary.opacity(0.2) : Color.black.opacity(0.05),
                    radius: isSelected ? 12 : 8,
                    x: 0,
                    y: isSelected ? 6 : 4)
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

// MARK: - User Role Enum
enum UserRole {
    case customer
    case worker
    case admin
    
    var title: String {
        switch self {
        case .customer: return "Customer"
        case .worker: return "Worker"
        case .admin: return "Admin"
        }
    }
    
    var description: String {
        switch self {
        case .customer: return "Find trusted workers for your tasks"
        case .worker: return "Offer your services and earn money"
        case .admin: return "Manage the platform"
        }
    }
    
    var icon: String {
        switch self {
        case .customer: return "person.fill"
        case .worker: return "hammer.fill"
        case .admin: return "crown.fill"
        }
    }
    
    var apiValue: String {
        switch self {
        case .customer: return "customer"
        case .worker: return "worker"
        case .admin: return "admin"
        }
    }
}

#Preview {
    RoleSelectionView()
}
