import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var portfolioManager: PortfolioManager
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Image(systemName: "house")
                    Text("Home")
                }
                .tag(0)
            
            ProjectsView()
                .tabItem {
                    Image(systemName: "square.grid.2x2")
                    Text("Projects")
                }
                .tag(1)
            
            ThemesView()
                .tabItem {
                    Image(systemName: "paintbrush")
                    Text("Themes")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Image(systemName: "person.circle")
                    Text("Profile")
                }
                .tag(3)
        }
        .accentColor(.black)
    }
}

#Preview {
    MainTabView()
        .environmentObject(PortfolioManager())
        .environmentObject(AuthenticationManager())
}