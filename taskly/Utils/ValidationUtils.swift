//
//  ValidationUtils.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import Foundation
import SwiftUI

struct ValidationUtils {
    
    // MARK: - Email Validation
    static func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    static func validateEmail(_ email: String) -> String? {
        if email.isEmpty {
            return "Email is required"
        }
        if !isValidEmail(email) {
            return "Please enter a valid email"
        }
        return nil
    }
    
    // MARK: - Password Validation
    static func validatePassword(_ password: String) -> String? {
        if password.isEmpty {
            return "Password is required"
        }
        if password.count < 8 {
            return "Password must be at least 8 characters"
        }
        return nil
    }
    
    static func getPasswordStrength(_ password: String) -> PasswordStrength {
        if password.isEmpty {
            return .none
        }
        
        var strength = 0
        
        // Length check
        if password.count >= 8 { strength += 1 }
        if password.count >= 12 { strength += 1 }
        
        // Contains uppercase
        if password.range(of: "[A-Z]", options: .regularExpression) != nil {
            strength += 1
        }
        
        // Contains lowercase
        if password.range(of: "[a-z]", options: .regularExpression) != nil {
            strength += 1
        }
        
        // Contains number
        if password.range(of: "[0-9]", options: .regularExpression) != nil {
            strength += 1
        }
        
        // Contains special character
        if password.range(of: "[!@#$%^&*(),.?\":{}|<>]", options: .regularExpression) != nil {
            strength += 1
        }
        
        switch strength {
        case 0...2:
            return .weak
        case 3...4:
            return .medium
        default:
            return .strong
        }
    }
    
    // MARK: - Name Validation
    static func validateName(_ name: String) -> String? {
        if name.isEmpty {
            return "Full name is required"
        }
        if name.count < 2 {
            return "Name must be at least 2 characters"
        }
        return nil
    }
    
    // MARK: - Phone Validation
    static func validatePhone(_ phone: String) -> String? {
        if phone.isEmpty {
            return "Phone number is required"
        }
        
        // Remove spaces and dashes
        let cleanedPhone = phone.replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "-", with: "")
        
        // Check if it's a valid phone format (international or local)
        let phoneRegex = "^[+]?[0-9]{10,15}$"
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        
        if !phonePredicate.evaluate(with: cleanedPhone) {
            return "Please enter a valid phone number"
        }
        
        return nil
    }
    
    // MARK: - Verification Code Validation
    static func validateVerificationCode(_ code: String) -> String? {
        if code.isEmpty {
            return "Verification code is required"
        }
        if code.count != 6 {
            return "Code must be 6 digits"
        }
        if !code.allSatisfy({ $0.isNumber }) {
            return "Code must contain only numbers"
        }
        return nil
    }
}

// MARK: - Password Strength Enum
enum PasswordStrength {
    case none
    case weak
    case medium
    case strong
    
    var color: Color {
        switch self {
        case .none:
            return .gray
        case .weak:
            return .error
        case .medium:
            return .warning
        case .strong:
            return .success
        }
    }
    
    var text: String {
        switch self {
        case .none:
            return ""
        case .weak:
            return "Weak"
        case .medium:
            return "Medium"
        case .strong:
            return "Strong"
        }
    }
    
    var progress: Double {
        switch self {
        case .none:
            return 0.0
        case .weak:
            return 0.33
        case .medium:
            return 0.66
        case .strong:
            return 1.0
        }
    }
}
