import SwiftUI

struct RootTabView: View {
    @State private var selectedTab: AppTab = .schedule
    @State private var lastContentTab: AppTab = .schedule
    @State private var showingPublishSheet = false

    var body: some View {
        TabView(selection: selectionBinding) {
            NavigationStack {
                ScheduleHomeView()
            }
            .tag(AppTab.schedule)
            .tabItem {
                Label("档期", systemImage: "calendar")
            }

            NavigationStack {
                TrendDashboardView()
            }
            .tag(AppTab.trend)
            .tabItem {
                Label("热度", systemImage: "flame")
            }

            Color.clear
                .tag(AppTab.publish)
                .tabItem {
                    Label("发布", systemImage: "plus.app")
                }

            NavigationStack {
                PortfolioHomeView()
            }
            .tag(AppTab.portfolio)
            .tabItem {
                Label("作品", systemImage: "square.grid.2x2")
            }

            NavigationStack {
                ProfileHomeView()
            }
            .tag(AppTab.profile)
            .tabItem {
                Label("我的", systemImage: "person.crop.circle")
            }
        }
        .tint(AppColors.actionRed)
        .overlay {
            if showingPublishSheet {
                PublishLauncherSheet(onClose: {
                    withAnimation(AnimationTokens.sheetTransition) {
                        showingPublishSheet = false
                    }
                })
                .zIndex(4)
            }
        }
    }

    private var selectionBinding: Binding<AppTab> {
        Binding(
            get: { selectedTab },
            set: { newValue in
                if newValue == .publish {
                    HapticsManager.mediumImpact()
                    showingPublishSheet = true
                    selectedTab = lastContentTab
                } else {
                    withAnimation(AnimationTokens.tabSwitch) {
                        selectedTab = newValue
                    }
                    lastContentTab = newValue
                }
            }
        )
    }
}

#Preview {
    RootTabView()
        .environmentObject(AppViewModel())
}
