//
//  Colors.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI

// MARK: - Theme Colors matching Android Material Design 3
extension Color {
    // Primary Colors
    static let primary = Color(hex: "2D6BFF")           // Vibrant Blue
    static let primaryVariant = Color(hex: "1A4FDB")    // Darker Blue
    static let secondary = Color(hex: "00D9A3")         // Teal Green
    
    // Background Colors
    static let surface = Color(hex: "F8F9FA")           // Light Gray
    static let background = Color.white                  // Pure White
    
    // Text Colors
    static let textPrimary = Color(hex: "1F2937")       // Dark Gray
    static let textSecondary = Color(hex: "6B7280")     // Medium Gray
    static let textHint = Color(hex: "9CA3AF")          // Light Gray
    
    // Status Colors
    static let error = Color(hex: "FF4757")             // Red
    static let success = Color(hex: "00D9A3")           // Teal (same as secondary)
    static let warning = Color(hex: "FFA726")           // Orange
    
    // Input Colors
    static let inputBackground = Color(hex: "F3F4F6")
    static let inputBorder = Color(hex: "E5E7EB")
    static let inputFocused = Color(hex: "2D6BFF")
    
    // Helper to create color from hex
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Gradient Extensions
extension LinearGradient {
    static let primaryGradient = LinearGradient(
        colors: [Color.primary, Color.primaryVariant],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let secondaryGradient = LinearGradient(
        colors: [Color.primary, Color.secondary],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let headerGradient = LinearGradient(
        colors: [Color.primary, Color.primaryVariant],
        startPoint: .top,
        endPoint: .bottom
    )
}
