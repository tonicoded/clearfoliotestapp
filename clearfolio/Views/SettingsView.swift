import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var portfolioManager: PortfolioManager
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var showingDeleteAlert = false
    @State private var showingSignOutAlert = false
    @State private var showingShareSheet = false
    
    var body: some View {
        NavigationView {
            List {
                profileSection
                
                portfolioSection
                
                accountSection
                
                aboutSection
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(url: portfolioManager.portfolioURL)
        }
        .alert("Sign Out", isPresented: $showingSignOutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Sign Out", role: .destructive) {
                Task {
                    await authManager.signOut()
                }
            }
        } message: {
            Text("Are you sure you want to sign out?")
        }
        .alert("Delete Account", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                Task {
                    try? await authManager.deleteAccount()
                }
            }
        } message: {
            Text("This action cannot be undone. Your portfolio and all data will be permanently deleted.")
        }
    }
    
    private var profileSection: some View {
        Section {
            if let profile = portfolioManager.userProfile {
                HStack(spacing: 16) {
                    if let imageURL = profile.profileImageURL,
                       let url = URL(string: imageURL) {
                        AsyncImage(url: url) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Circle()
                                .fill(Color(.systemGray5))
                                .overlay(
                                    Image(systemName: "person.fill")
                                        .foregroundColor(.gray)
                                )
                        }
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                    } else {
                        Circle()
                            .fill(Color(.systemGray5))
                            .frame(width: 60, height: 60)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .foregroundColor(.gray)
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(profile.name)
                            .font(.headline)
                        
                        Text(profile.title)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("@\(profile.handle)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                    
                    Spacer()
                    
                    NavigationLink(destination: ProfileEditorView()) {
                        Text("Edit")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                }
                .padding(.vertical, 8)
            }
        }
    }
    
    private var portfolioSection: some View {
        Section("Portfolio") {
            HStack {
                Image(systemName: "globe")
                    .foregroundColor(.blue)
                    .frame(width: 20)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Portfolio URL")
                        .font(.headline)
                    
                    Text(portfolioManager.portfolioURL)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: { showingShareSheet = true }) {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(.blue)
                }
            }
            
            HStack {
                Image(systemName: portfolioManager.userProfile?.isPublished == true ? "eye" : "eye.slash")
                    .foregroundColor(portfolioManager.userProfile?.isPublished == true ? .green : .orange)
                    .frame(width: 20)
                
                Text("Portfolio Status")
                    .font(.headline)
                
                Spacer()
                
                Text(portfolioManager.userProfile?.isPublished == true ? "Published" : "Draft")
                    .font(.subheadline)
                    .foregroundColor(portfolioManager.userProfile?.isPublished == true ? .green : .orange)
            }
            
            Button(action: togglePortfolioStatus) {
                HStack {
                    Image(systemName: portfolioManager.userProfile?.isPublished == true ? "minus.circle" : "checkmark.circle")
                        .foregroundColor(portfolioManager.userProfile?.isPublished == true ? .red : .green)
                        .frame(width: 20)
                    
                    Text(portfolioManager.userProfile?.isPublished == true ? "Unpublish Portfolio" : "Publish Portfolio")
                        .font(.headline)
                        .foregroundColor(portfolioManager.userProfile?.isPublished == true ? .red : .green)
                    
                    Spacer()
                }
            }
            .disabled(!portfolioManager.isPortfolioComplete)
        }
    }
    
    private var accountSection: some View {
        Section("Account") {
            Button(action: { showingSignOutAlert = true }) {
                HStack {
                    Image(systemName: "arrow.right.square")
                        .foregroundColor(.orange)
                        .frame(width: 20)
                    
                    Text("Sign Out")
                        .font(.headline)
                        .foregroundColor(.orange)
                    
                    Spacer()
                }
            }
            
            Button(action: { showingDeleteAlert = true }) {
                HStack {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                        .frame(width: 20)
                    
                    Text("Delete Account")
                        .font(.headline)
                        .foregroundColor(.red)
                    
                    Spacer()
                }
            }
        }
    }
    
    private var aboutSection: some View {
        Section("About") {
            HStack {
                Image(systemName: "info.circle")
                    .foregroundColor(.blue)
                    .frame(width: 20)
                
                Text("Version")
                    .font(.headline)
                
                Spacer()
                
                Text("1.0.0")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Link(destination: URL(string: "https://clearfolio.io/privacy")!) {
                HStack {
                    Image(systemName: "hand.raised")
                        .foregroundColor(.blue)
                        .frame(width: 20)
                    
                    Text("Privacy Policy")
                        .font(.headline)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.up.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Link(destination: URL(string: "https://clearfolio.io/terms")!) {
                HStack {
                    Image(systemName: "doc.text")
                        .foregroundColor(.blue)
                        .frame(width: 20)
                    
                    Text("Terms of Service")
                        .font(.headline)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.up.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Link(destination: URL(string: "mailto:support@clearfolio.io")!) {
                HStack {
                    Image(systemName: "envelope")
                        .foregroundColor(.blue)
                        .frame(width: 20)
                    
                    Text("Contact Support")
                        .font(.headline)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.up.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    private func togglePortfolioStatus() {
        Task {
            do {
                if portfolioManager.userProfile?.isPublished == true {
                    try await portfolioManager.unpublishPortfolio()
                } else {
                    try await portfolioManager.publishPortfolio()
                }
            } catch {
                print("Failed to toggle portfolio status: \(error)")
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(PortfolioManager())
        .environmentObject(AuthenticationManager())
}