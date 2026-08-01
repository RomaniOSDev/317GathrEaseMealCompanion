import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var store: AppDataStore

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch store.selectedTab {
                case 0: RecipesView()
                case 1: KitchenView()
                case 2: BadgesView()
                default: SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            KitchenDockTabBar(selectedTab: $store.selectedTab)
        }
        .overlay(alignment: .top) {
            if let achievement = store.bannerAchievement {
                AchievementBanner(achievement: achievement, shake: store.bannerShake)
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
                            withAnimation {
                                if store.bannerAchievement?.id == achievement.id {
                                    store.bannerAchievement = nil
                                }
                            }
                        }
                    }
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: store.bannerAchievement?.id)
    }
}
