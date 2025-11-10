//
//  tasklyApp.swift
//  taskly
//
//  Created by Baha on 7/11/2025.
//

import SwiftUI
import GoogleSignIn

@main
struct tasklyApp: App {
    var body: some Scene {
        WindowGroup {
            SplashView()
                .onOpenURL { url in
                    // Handle Google Sign-In URL callback
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
}
