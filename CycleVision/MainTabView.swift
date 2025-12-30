import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.white
        
        let orange = UIColor(red: 1.0, green: 0.45, blue: 0.0, alpha: 1.0)
        appearance.stackedLayoutAppearance.selected.iconColor = orange
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: orange]
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            MyBikesView()
                .tabItem {
                    Label("Bikes", systemImage: "bicycle")
                }
                .tag(1)
            
            MaintenanceView()
                .tabItem {
                    Label("Service", systemImage: "wrench.and.screwdriver")
                }
                .tag(2)
            
            ChecklistView()
                .tabItem {
                    Label("Checklists", systemImage: "checklist")
                }
                .tag(3)
            
            GuideView()
                .tabItem {
                    Label("Guide", systemImage: "book.fill")
                }
                .tag(4)
        }
        .tint(AppTheme.primaryOrange)
    }
}

#Preview {
    MainTabView()
        .environmentObject(DataManager.shared)
}

