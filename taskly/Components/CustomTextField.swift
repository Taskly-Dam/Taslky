//
//  CustomTextField.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI

struct CustomTextField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var errorMessage: String? = nil
    
    @State private var isSecureVisible = false
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(isFocused ? .primary : .textHint)
                    .frame(width: 20)
                
                ZStack {
                    if isSecure && !isSecureVisible {
                        SecureField(placeholder, text: $text)
                            .font(.bodyMedium)
                            .foregroundColor(.textPrimary)
                            .textContentType(.password)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                            .focused($isFocused)
                    } else {
                        TextField(placeholder, text: $text)
                            .font(.bodyMedium)
                            .foregroundColor(.textPrimary)
                            .keyboardType(keyboardType)
                            .textContentType(isSecure ? .password : nil)
                            .autocapitalization(isSecure ? .none : .none)
                            .disableAutocorrection(true)
                            .focused($isFocused)
                    }
                }
                
                if isSecure {
                    Button(action: { 
                        isSecureVisible.toggle()
                    }) {
                        Image(systemName: isSecureVisible ? "eye.slash.fill" : "eye.fill")
                            .foregroundColor(.textHint)
                            .frame(width: 24, height: 24)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding()
            .background(Color.inputBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        errorMessage != nil ? Color.error :
                        isFocused ? Color.primary : Color.inputBorder,
                        lineWidth: isFocused ? 2 : 1
                    )
            )
            
            if let error = errorMessage {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.caption)
                    Text(error)
                        .font(.caption)
                }
                .foregroundColor(.error)
            }
        }
    }
}

struct PhoneTextField: View {
    let placeholder: String
    @Binding var text: String
    var errorMessage: String? = nil
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Image(systemName: "phone.fill")
                    .foregroundColor(isFocused ? .primary : .textHint)
                    .frame(width: 20)
                
                TextField(placeholder, text: $text)
                    .font(.bodyMedium)
                    .foregroundColor(.textPrimary)
                    .keyboardType(.phonePad)
                    .focused($isFocused)
            }
            .padding()
            .background(Color.inputBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        errorMessage != nil ? Color.error :
                        isFocused ? Color.primary : Color.inputBorder,
                        lineWidth: isFocused ? 2 : 1
                    )
            )
            
            if let error = errorMessage {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.caption)
                    Text(error)
                        .font(.caption)
                }
                .foregroundColor(.error)
            }
        }
    }
}
