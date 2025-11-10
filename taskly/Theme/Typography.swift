//
//  Typography.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI

// MARK: - Typography matching Android Material Design 3
extension Font {
    // App Name / Large Titles
    static let appName = Font.system(size: 36, weight: .bold)
    
    // Headlines
    static let headline1 = Font.system(size: 32, weight: .semibold)
    static let headline2 = Font.system(size: 28, weight: .semibold)
    static let headline3 = Font.system(size: 24, weight: .semibold)
    static let headline4 = Font.system(size: 20, weight: .semibold)
    
    // Body Text
    static let bodyLarge = Font.system(size: 18, weight: .regular)
    static let bodyMedium = Font.system(size: 16, weight: .regular)
    static let bodySmall = Font.system(size: 14, weight: .regular)
    
    // Labels
    static let labelLarge = Font.system(size: 16, weight: .medium)
    static let labelMedium = Font.system(size: 14, weight: .medium)
    static let labelSmall = Font.system(size: 12, weight: .medium)
    
    // Buttons
    static let button = Font.system(size: 16, weight: .semibold)
    static let buttonSmall = Font.system(size: 14, weight: .semibold)
    
    // Caption
    static let caption = Font.system(size: 12, weight: .regular)
    static let captionSmall = Font.system(size: 11, weight: .regular)
}

// MARK: - Text Style Modifiers
extension Text {
    func appNameStyle() -> some View {
        self.font(.appName)
            .foregroundColor(.primary)
    }
    
    func headlineStyle() -> some View {
        self.font(.headline3)
            .foregroundColor(.textPrimary)
    }
    
    func bodyStyle() -> some View {
        self.font(.bodyMedium)
            .foregroundColor(.textPrimary)
    }
    
    func labelStyle() -> some View {
        self.font(.labelMedium)
            .foregroundColor(.textSecondary)
    }
    
    func captionStyle() -> some View {
        self.font(.caption)
            .foregroundColor(.textHint)
    }
}
