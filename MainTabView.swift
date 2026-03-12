import SwiftUI

struct MainTabView: View {
    @AppStorage("selectedTab") var selectedTab: Int = 0
    
    // UUIDs to force reset of NavigationStacks (pop to root)
    @State private var homeTabId = UUID()
    @State private var casesTabId = UUID()
    @State private var insightsTabId = UUID()
    @State private var settingsTabId = UUID()
    
    var body: some View {
        TabView(selection: Binding(
            get: { selectedTab },
            set: { newValue in
                if newValue == selectedTab {
                    // Tapped the currently active tab: pop to root
                    switch newValue {
                    case 0: homeTabId = UUID()
                    case 1: casesTabId = UUID()
                    case 2: insightsTabId = UUID()
                    case 3: settingsTabId = UUID()
                    default: break
                    }
                } else {
                    // Switched to a different tab
                    if newValue == 0 {
                        // Always go to root of Home directly if asked
                        homeTabId = UUID()
                    }
                }
                selectedTab = newValue
            }
        )) {
            NavigationStack {
                DoctorHomeView()
            }
            .id(homeTabId)
            .tabItem {
                Label("Home", systemImage: selectedTab == 0 ? "house.fill" : "house")
            }
            .tag(0)
            
            NavigationStack {
                CasesListView()
            }
            .id(casesTabId)
            .tabItem {
                Label("Cases", systemImage: selectedTab == 1 ? "briefcase.fill" : "briefcase")
            }
            .tag(1)
            
            NavigationStack {
                InsightsView()
            }
            .id(insightsTabId)
            .tabItem {
                Label("Insights", systemImage: selectedTab == 2 ? "chart.bar.fill" : "chart.bar")
            }
            .tag(2)
            
            NavigationStack {
                SettingsView()
            }
            .id(settingsTabId)
            .tabItem {
                Label("Settings", systemImage: selectedTab == 3 ? "gearshape.fill" : "gearshape")
            }
            .tag(3)
        }
        .accentColor(.blue)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithDefaultBackground()
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    MainTabView()
}
