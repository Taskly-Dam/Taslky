//
//  SplashView.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import SwiftUI

struct SplashView: View {
    @State private var isActive = false
    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0
    @State private var textOpacity: Double = 0
    
    var body: some View {
        ZStack {
            // White background
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 32) {
                Spacer()
                
                // Real app logo - bigger and centered
                Image("TasklyLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 220, height: 220)
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)
                
                // Tagline only
                Text("Connect with trusted local workers")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .opacity(textOpacity)
                
                Spacer()
                
                // Loading indicator
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .primary))
                    .scaleEffect(1.3)
                    .opacity(textOpacity)
                
                Spacer()
                    .frame(height: 80)
            }
            .padding(.horizontal, 32)
        }
        .onAppear {
            startAnimations()
            checkAuthAndNavigate()
        }
        .fullScreenCover(isPresented: $isActive) {
            if AuthRepository.shared.isLoggedIn() {
                MainDashboardView()
            } else {
                RoleSelectionView()
            }
        }
    }
    
    private func startAnimations() {
        // Logo animation with smooth spring
        withAnimation(.spring(response: 0.8, dampingFraction: 0.7, blendDuration: 0)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }
        
        // Text fade in
        withAnimation(.easeIn(duration: 0.8).delay(0.4)) {
            textOpacity = 1.0
        }
    }
    
    private func checkAuthAndNavigate() {
        // Navigate after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation {
                isActive = true
            }
        }
    }
}

// MARK: - Floating Particles
struct FloatingParticles: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            ForEach(0..<20, id: \.self) { index in
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: CGFloat.random(in: 4...12))
                    .position(
                        x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                        y: animate ? -50 : UIScreen.main.bounds.height + 50
                    )
                    .animation(
                        Animation.linear(duration: Double.random(in: 10...20))
                            .repeatForever(autoreverses: false)
                            .delay(Double.random(in: 0...5)),
                        value: animate
                    )
            }
        }
        .onAppear {
            animate = true
        }
    }
}

#Preview {
    SplashView()
}
