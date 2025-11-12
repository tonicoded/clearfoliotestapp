//
//  ContentView.swift
//  clearfolio
//
//  Created by Anthony Verruijt on 11/11/2025.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var portfolioManager: PortfolioManager
    
    var body: some View {
        Group {
            if authManager.isLoading {
                SplashView()
            } else if authManager.isAuthenticated {
                if portfolioManager.userProfile?.handle.isEmpty != false {
                    OnboardingFlow()
                } else {
                    MainTabView()
                }
            } else {
                WelcomeView()
            }
        }
        .onAppear {
            if authManager.isAuthenticated, let userID = authManager.currentUser?.id {
                Task {
                    await portfolioManager.loadUserPortfolio(userID: userID)
                }
            }
        }
    }
}

struct SplashView: View {
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 32) {
                Circle()
                    .fill(.white.opacity(0.1))
                    .frame(width: 100, height: 100)
                    .overlay(
                        Image(systemName: "square.grid.2x2")
                            .font(.system(size: 40, weight: .light))
                            .foregroundColor(.white)
                    )
                    .background {
                        Circle()
                            .fill(.white.opacity(0.05))
                            .scaleEffect(1.3)
                            .blur(radius: 20)
                    }
                
                VStack(spacing: 16) {
                    Text("ClearFolio")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundColor(.white)
                    
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white.opacity(0.7)))
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthenticationManager())
        .environmentObject(PortfolioManager())
}
