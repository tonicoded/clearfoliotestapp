//
//  clearfolioApp.swift
//  clearfolio
//
//  Created by Anthony Verruijt on 11/11/2025.
//

import SwiftUI

@main
struct ClearFolioApp: App {
    @StateObject private var authManager = AuthenticationManager()
    @StateObject private var portfolioManager = PortfolioManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authManager)
                .environmentObject(portfolioManager)
                .preferredColorScheme(.light)
        }
    }
}
