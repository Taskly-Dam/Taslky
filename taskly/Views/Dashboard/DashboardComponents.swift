//
//  DashboardComponents.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI

// MARK: - Quick Access Section
struct PremiumQuickAccessSection: View {
    let quickActions = [
        QuickAccessItem(title: "Messages", subtitle: "7 nouveaux", icon: "message.fill", color: .primary),
        QuickAccessItem(title: "Revenus", subtitle: "1247€ ce mois", icon: "dollarsign.circle.fill", color: .secondary),
        QuickAccessItem(title: "Historique", subtitle: "42 services", icon: "clock.fill", color: .primaryVariant),
        QuickAccessItem(title: "Suivi", subtitle: "En temps réel", icon: "location.fill", color: .warning)
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Accès Rapide")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Button(action: {}) {
                    Text("Voir tout")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.primary)
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(quickActions, id: \.title) { action in
                        PremiumQuickAccessCard(action: action)
                    }
                }
            }
        }
    }
}

// MARK: - Quick Access Card
struct PremiumQuickAccessCard: View {
    let action: QuickAccessItem
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {}) {
            VStack(alignment: .leading, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(action.color.opacity(0.1))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: action.icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(action.color)
                }
                
                Spacer()
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(action.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.textPrimary)
                    
                    Text(action.subtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.textSecondary)
                }
            }
            .frame(width: 130, height: 110)
            .padding(16)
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

// MARK: - Services Section
struct PremiumServicesSection: View {
    let userRole: String
    
    let services = [
        ServiceItem(
            name: "Marie Dubois",
            service: "Réparation Arvor",
            time: "14h30 - 16h00",
            price: "85€",
            status: "En cours",
            statusColor: .warning
        ),
        ServiceItem(
            name: "Jean Martin",
            service: "Installation robinet",
            time: "Demain 10h00",
            price: "120€",
            status: "Programmé",
            statusColor: .primary
        )
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Services en Cours")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Button(action: {}) {
                    Text("Voir tout")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.primary)
                }
            }
            
            VStack(spacing: 12) {
                ForEach(services, id: \.name) { service in
                    PremiumServiceCard(service: service)
                }
            }
        }
    }
}

// MARK: - Service Card
struct PremiumServiceCard: View {
    let service: ServiceItem
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {}) {
            HStack(spacing: 16) {
                // Profile Picture
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.primary, Color.secondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 52, height: 52)
                    
                    Text(getInitials(from: service.name))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                }
                
                // Service Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(service.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.textPrimary)
                    
                    Text(service.service)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.textSecondary)
                    
                    Text(service.time)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.textHint)
                }
                
                Spacer()
                
                // Status and Price
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Text(service.status)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(service.statusColor)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(service.statusColor.opacity(0.1))
                            .cornerRadius(12)
                    }
                    
                    Text(service.price)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.textPrimary)
                }
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
            .scaleEffect(isPressed ? 0.98 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.spring(response: 0.3)) { isPressed = true } }
                .onEnded { _ in withAnimation(.spring(response: 0.3)) { isPressed = false } }
        )
    }
    
    private func getInitials(from name: String) -> String {
        let components = name.components(separatedBy: " ")
        return components.compactMap { $0.first?.uppercased() }.prefix(2).joined()
    }
}

// MARK: - Bottom Navigation
struct PremiumBottomNavigation: View {
    @Binding var selectedTab: Int
    let onProfileTap: () -> Void
    
    let navItems = [
        BottomNavItem(title: "Accueil", icon: "house.fill"),
        BottomNavItem(title: "Historique", icon: "clock.fill"),
        BottomNavItem(title: "Revenus", icon: "dollarsign.circle.fill"),
        BottomNavItem(title: "Profil", icon: "person.fill")
    ]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<navItems.count, id: \.self) { index in
                PremiumBottomNavItem(
                    item: navItems[index],
                    isSelected: selectedTab == index,
                    onTap: {
                        selectedTab = index
                        if index == 3 {
                            onProfileTap()
                        }
                    }
                )
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(
            Color.white
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: -2)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}

// MARK: - Bottom Nav Item
struct PremiumBottomNavItem: View {
    let item: BottomNavItem
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Image(systemName: item.icon)
                    .font(.system(size: 22, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .primary : .textHint)
                
                Text(item.title)
                    .font(.system(size: 12, weight: isSelected ? .semibold : .medium))
                    .foregroundColor(isSelected ? .primary : .textHint)
            }
            .frame(maxWidth: .infinity)
            .scaleEffect(isSelected ? 1.1 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct BottomNavItem {
    let title: String
    let icon: String
}
