//
//  CodeInputField.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI

// MARK: - Generic Code Input Field
struct CodeInputField<Field: Hashable>: View {
    @Binding var text: String
    @FocusState.Binding var focusedField: Field?
    let field: Field
    var nextField: Field?
    var previousField: Field?
    
    var body: some View {
        TextField("", text: $text)
            .font(.system(size: 24, weight: .bold))
            .foregroundColor(.textPrimary)
            .multilineTextAlignment(.center)
            .keyboardType(.numberPad)
            .frame(width: 50, height: 60)
            .background(Color.inputBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        focusedField == field ? Color.primary : Color.inputBorder,
                        lineWidth: focusedField == field ? 2 : 1
                    )
            )
            .focused($focusedField, equals: field)
            .onChange(of: text) { newValue in
                // Only allow numbers
                let filtered = newValue.filter { $0.isNumber }
                
                if filtered != newValue {
                    text = filtered
                    return
                }
                
                // Only allow single digit
                if filtered.count > 1 {
                    text = String(filtered.prefix(1))
                    return
                }
                
                // Move to next field after a short delay
                if !filtered.isEmpty, let next = nextField {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        focusedField = next
                    }
                }
            }
    }
}
