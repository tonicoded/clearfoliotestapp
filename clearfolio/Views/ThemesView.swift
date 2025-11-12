import SwiftUI

struct ThemesView: View {
    @EnvironmentObject var portfolioManager: PortfolioManager
    @State private var selectedTheme: PortfolioTheme?
    @State private var showingPreview = false
    
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(PortfolioTheme.defaultThemes) { theme in
                        ThemeCard(
                            theme: theme,
                            isSelected: theme.id == portfolioManager.selectedTheme.id,
                            onSelect: {
                                selectTheme(theme)
                            },
                            onPreview: {
                                selectedTheme = theme
                                showingPreview = true
                            }
                        )
                    }
                }
                .padding()
            }
            .navigationTitle("Themes")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showingPreview) {
            if let theme = selectedTheme {
                ThemePreviewView(theme: theme)
            }
        }
    }
    
    private func selectTheme(_ theme: PortfolioTheme) {
        Task {
            try? await portfolioManager.updateTheme(theme)
        }
    }
}

struct ThemeCard: View {
    let theme: PortfolioTheme
    let isSelected: Bool
    let onSelect: () -> Void
    let onPreview: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            themePreview
            
            VStack(spacing: 4) {
                HStack {
                    Text(theme.name)
                        .font(.headline)
                    
                    Spacer()
                    
                    if theme.isNew {
                        Text("NEW")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.orange)
                            .cornerRadius(4)
                    }
                    
                    if theme.isPremium {
                        Image(systemName: "crown.fill")
                            .font(.caption)
                            .foregroundColor(.yellow)
                    }
                }
                
                Text(theme.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            HStack(spacing: 8) {
                Button(action: onPreview) {
                    Text("Preview")
                        .font(.caption)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 32)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                }
                
                Button(action: onSelect) {
                    Text(isSelected ? "Selected" : "Use")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(isSelected ? .white : .black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 32)
                        .background(isSelected ? Color.black : Color.black.opacity(0.1))
                        .cornerRadius(8)
                }
                .disabled(isSelected)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isSelected ? Color.black : Color.clear, lineWidth: 2)
        )
    }
    
    private var themePreview: some View {
        VStack(spacing: 8) {
            Rectangle()
                .fill(LinearGradient(
                    gradient: Gradient(colors: [
                        theme.primarySwiftUIColor,
                        theme.secondarySwiftUIColor
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(height: 60)
                .cornerRadius(theme.cardStyle.cornerRadius)
                .shadow(radius: theme.cardStyle.shadowRadius)
            
            HStack(spacing: 4) {
                Circle()
                    .fill(theme.primarySwiftUIColor)
                    .frame(width: 12, height: 12)
                
                Circle()
                    .fill(theme.secondarySwiftUIColor)
                    .frame(width: 12, height: 12)
                
                Circle()
                    .fill(theme.backgroundSwiftUIColor)
                    .frame(width: 12, height: 12)
                
                Spacer()
            }
        }
        .padding()
        .background(theme.backgroundSwiftUIColor)
        .cornerRadius(12)
    }
}

struct ThemePreviewView: View {
    let theme: PortfolioTheme
    @EnvironmentObject var portfolioManager: PortfolioManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    mockHeader
                    
                    mockProjectsGrid
                    
                    Spacer(minLength: 100)
                }
                .padding()
                .background(theme.backgroundSwiftUIColor)
            }
            .background(theme.backgroundSwiftUIColor)
            .navigationTitle("Theme Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Use Theme") {
                        Task {
                            try? await portfolioManager.updateTheme(theme)
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    private var mockHeader: some View {
        VStack(spacing: 16) {
            Circle()
                .fill(theme.primarySwiftUIColor)
                .frame(width: 80, height: 80)
                .overlay(
                    Text("JD")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                )
            
            VStack(spacing: 4) {
                Text("John Doe")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(theme.textSwiftUIColor)
                
                Text("iOS Developer")
                    .font(.headline)
                    .foregroundColor(theme.primarySwiftUIColor)
                
                Text("Building beautiful apps with Swift and SwiftUI. Passionate about clean code and user experience.")
                    .font(.body)
                    .foregroundColor(theme.textSwiftUIColor.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .lineSpacing(theme.typography.lineSpacing)
            }
        }
    }
    
    private var mockProjectsGrid: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Projects")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(theme.textSwiftUIColor)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(0..<4, id: \.self) { index in
                    mockProjectCard(title: "Project \(index + 1)")
                }
            }
        }
    }
    
    private func mockProjectCard(title: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Rectangle()
                .fill(theme.secondarySwiftUIColor)
                .frame(height: 100)
                .cornerRadius(theme.cardStyle.cornerRadius)
            
            Text(title)
                .font(.headline)
                .foregroundColor(theme.textSwiftUIColor)
            
            Text("A sample project description")
                .font(.caption)
                .foregroundColor(theme.textSwiftUIColor.opacity(0.7))
                .lineLimit(2)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: theme.cardStyle.cornerRadius)
                .fill(Color.white.opacity(0.8))
                .shadow(radius: theme.cardStyle.shadowRadius)
        )
    }
}

#Preview {
    ThemesView()
        .environmentObject(PortfolioManager())
}