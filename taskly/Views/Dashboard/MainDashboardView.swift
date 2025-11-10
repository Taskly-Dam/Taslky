//
//  MainDashboardView.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI
import Combine

struct MainDashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @State private var selectedTab = 0
    @State private var showProfile = false
    @State private var headerAppear = false
    @State private var contentAppear = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.surface
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Premium Header with Gradient
                    PremiumDashboardHeader(
                        userName: viewModel.user?.fullName ?? "User",
                        userRole: viewModel.user?.role.uppercased() ?? "CUSTOMER",
                        onLogout: { logout() },
                        onNotifications: { }
                    )
                    .opacity(headerAppear ? 1 : 0)
                    .offset(y: headerAppear ? 0 : -20)
                    
                    // Main Content
                    ScrollView {
                        VStack(spacing: 32) {
                            Spacer()
                                .frame(height: 24)
                            
                            // Quick Access Section
                            PremiumQuickAccessSection()
                            
                            // Services Section
                            PremiumServicesSection(userRole: viewModel.user?.role ?? "customer")
                            
                            Spacer()
                                .frame(height: 100)
                        }
                        .padding(.horizontal, 20)
                        .opacity(contentAppear ? 1 : 0)
                    }
                    
                    // Bottom Navigation
                    PremiumBottomNavigation(
                        selectedTab: $selectedTab,
                        onProfileTap: { showProfile = true }
                    )
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showProfile) {
                ProfileView()
            }
            .onAppear {
                viewModel.loadUser()
                withAnimation(.easeOut(duration: 0.8)) {
                    headerAppear = true
                }
                withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
                    contentAppear = true
                }
            }
        }
    }
    
    private func logout() {
        AuthRepository.shared.logout()
        // The app will restart and show splash screen
        exit(0)
    }
}

// MARK: - Premium Dashboard Header
struct PremiumDashboardHeader: View {
    let userName: String
    let userRole: String
    let onLogout: () -> Void
    let onNotifications: () -> Void
    
    var body: some View {
        ZStack {
            LinearGradient.headerGradient
            
            VStack(spacing: 28) {
                // Top Row
                HStack {
                    // Profile Avatar
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.3), Color.white.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 56, height: 56)
                            
                            Text(getInitials(from: userName))
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Bonjour, \(userName.components(separatedBy: " ").first ?? userName)!")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text(getRoleText(userRole))
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.85))
                        }
                    }
                    
                    Spacer()
                    
                    // Action Buttons
                    HStack(spacing: 12) {
                        Button(action: onNotifications) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.white.opacity(0.15))
                                    .frame(width: 44, height: 44)
                                
                                Image(systemName: "bell.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.white)
                            }
                        }
                        
                        Button(action: onLogout) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.white.opacity(0.15))
                                    .frame(width: 44, height: 44)
                                
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                    .font(.system(size: 20))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                }
                
                // Stats Row
                PremiumStatsRow(userRole: userRole)
            }
            .padding(24)
        }
    }
    
    private func getInitials(from name: String) -> String {
        let components = name.components(separatedBy: " ")
        let initials = components.compactMap { $0.first?.uppercased() }.prefix(2).joined()
        return initials
    }
    
    private func getRoleText(_ role: String) -> String {
        switch role.uppercased() {
        case "WORKER": return "Professionnel"
        case "CUSTOMER": return "Client"
        case "ADMIN": return "Administrateur"
        default: return "Utilisateur"
        }
    }
}

// MARK: - Premium Stats Row
struct PremiumStatsRow: View {
    let userRole: String
    
    var stats: [StatItem] {
        switch userRole.uppercased() {
        case "CUSTOMER":
            return [
                StatItem(label: "Tâches", value: "12", icon: "doc.text.fill", color: .primary),
                StatItem(label: "Note", value: "4.9", icon: "star.fill", color: .warning),
                StatItem(label: "Revenus", value: "1247€", icon: "dollarsign.circle.fill", color: .secondary)
            ]
        case "WORKER":
            return [
                StatItem(label: "Services", value: "8", icon: "briefcase.fill", color: .primary),
                StatItem(label: "Note", value: "4.8", icon: "star.fill", color: .warning),
                StatItem(label: "Revenus", value: "2150€", icon: "dollarsign.circle.fill", color: .secondary)
            ]
        default:
            return [
                StatItem(label: "Utilisateurs", value: "156", icon: "person.3.fill", color: .primary),
                StatItem(label: "Tâches", value: "89", icon: "doc.text.fill", color: .secondary),
                StatItem(label: "Revenus", value: "15.2K€", icon: "chart.line.uptrend.xyaxis", color: .primaryVariant)
            ]
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(stats, id: \.label) { stat in
                PremiumStatCard(stat: stat)
            }
        }
    }
}

// MARK: - Premium Stat Card
struct PremiumStatCard: View {
    let stat: StatItem
    @State private var isPressed = false
    
    var body: some View {
        Button(action: { }) {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(stat.color.opacity(0.1))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: stat.icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(stat.color)
                }
                
                Text(stat.value)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.textPrimary)
                
                Text(stat.label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.spring(response: 0.3)) { isPressed = true } }
                .onEnded { _ in withAnimation(.spring(response: 0.3)) { isPressed = false } }
        )
    }
}

// MARK: - Data Models
struct StatItem {
    let label: String
    let value: String
    let icon: String
    let color: Color
}

struct QuickAccessItem {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
}

struct ServiceItem {
    let name: String
    let service: String
    let time: String
    let price: String
    let status: String
    let statusColor: Color
}

// MARK: - Dashboard ViewModel
@MainActor
class DashboardViewModel: ObservableObject {
    @Published var user: User?
    
    init() {
        self.user = nil
    }
    
    func loadUser() {
        user = AuthRepository.shared.getCurrentUser()
    }
}

#Preview {
    MainDashboardView()
}
