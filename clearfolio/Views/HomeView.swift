import SwiftUI

struct HomeView: View {
    @EnvironmentObject var portfolioManager: PortfolioManager
    @State private var showingShareSheet = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    portfolioCard
                    
                    if let analytics = portfolioManager.analytics {
                        analyticsSection(analytics)
                    }
                    
                    quickActionsSection
                    
                    if !portfolioManager.projects.isEmpty {
                        recentProjectsSection
                    }
                }
                .padding()
            }
            .navigationTitle("Portfolio")
            .refreshable {
                if let userID = portfolioManager.userProfile?.id {
                    await portfolioManager.loadUserPortfolio(userID: userID)
                }
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(url: portfolioManager.portfolioURL)
        }
    }
    
    private var portfolioCard: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    if let profile = portfolioManager.userProfile {
                        Text(profile.name)
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("@\(profile.handle)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                statusBadge
            }
            
            HStack(spacing: 12) {
                Button(action: { showingShareSheet = true }) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Share")
                    }
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.black)
                    .cornerRadius(20)
                }
                
                Button(action: openPortfolio) {
                    HStack {
                        Image(systemName: "safari")
                        Text("View Live")
                    }
                    .font(.subheadline)
                    .foregroundColor(.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(20)
                }
                
                Spacer()
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
    
    private var statusBadge: some View {
        Group {
            if portfolioManager.userProfile?.isPublished == true {
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                    Text("Live")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.green.opacity(0.1))
                .cornerRadius(8)
            } else {
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 8, height: 8)
                    Text("Draft")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(8)
            }
        }
    }
    
    private func analyticsSection(_ analytics: PortfolioAnalytics) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Analytics")
                .font(.headline)
            
            HStack(spacing: 20) {
                StatCard(title: "Total Views", value: "\(analytics.totalViews)", color: .blue)
                StatCard(title: "This Week", value: "\(analytics.viewsThisWeek)", color: .green)
                StatCard(title: "Visitors", value: "\(analytics.uniqueVisitors)", color: .purple)
            }
        }
    }
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)
            
            HStack(spacing: 12) {
                NavigationLink(destination: ProjectEditorView()) {
                    ActionCard(
                        icon: "plus.circle.fill",
                        title: "Add Project",
                        color: .blue
                    )
                }
                
                NavigationLink(destination: ThemesView()) {
                    ActionCard(
                        icon: "paintbrush.fill",
                        title: "Change Theme",
                        color: .purple
                    )
                }
                
                NavigationLink(destination: ProfileEditorView()) {
                    ActionCard(
                        icon: "person.fill",
                        title: "Edit Profile",
                        color: .orange
                    )
                }
            }
        }
    }
    
    private var recentProjectsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Projects")
                    .font(.headline)
                
                Spacer()
                
                NavigationLink(destination: ProjectsView()) {
                    Text("View All")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
            }
            
            LazyVStack(spacing: 12) {
                ForEach(Array(portfolioManager.projects.prefix(3))) { project in
                    ProjectRowView(project: project)
                }
            }
        }
    }
    
    private func openPortfolio() {
        if let url = URL(string: portfolioManager.portfolioURL) {
            UIApplication.shared.open(url)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct ActionCard: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 80)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct ProjectRowView: View {
    let project: Project
    
    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: project.coverImageURL ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(Color(.systemGray5))
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }
            .frame(width: 60, height: 60)
            .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(project.title)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(project.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let url: String
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let items: [Any] = [
            "Check out my portfolio: \(url)",
            URL(string: url) as Any
        ].compactMap { $0 }
        
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    HomeView()
        .environmentObject(PortfolioManager())
}