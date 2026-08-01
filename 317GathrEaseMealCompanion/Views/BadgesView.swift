import SwiftUI

struct BadgesView: View {
    @EnvironmentObject private var store: AppDataStore

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Culinary Badges")
                    .font(.custom("Georgia", size: 30))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text("Milestones from your kitchen journey")
                    .font(.system(size: 14, design: .rounded))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 10)

            ScrollView {
                LazyVStack(spacing: 14) {
                    ForEach(AchievementCatalog.all) { achievement in
                        badgeCard(achievement)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 96)
            }
        }
        .kitchenScreenBackground()
    }

    private func badgeCard(_ achievement: Achievement) -> some View {
        let unlocked = store.isUnlocked(achievement)
        let current = min(store.progress(for: achievement), achievement.threshold)
        return HStack(spacing: 14) {
            Image(systemName: achievement.symbolName)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(unlocked ? Color("AppPrimary") : Color("AppTextSecondary"))
                .frame(width: 52, height: 52)
                .background(
                    Circle()
                        .fill(Color("AppBackground").opacity(unlocked ? 0.7 : 0.35))
                )

            VStack(alignment: .leading, spacing: 6) {
                Text(achievement.title)
                    .font(.custom("Georgia", size: 18))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(achievement.detail)
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(Color("AppTextSecondary"))
                ProgressView(value: Double(current), total: Double(achievement.threshold))
                    .tint(Color("AppPrimary"))
                Text("\(current)/\(achievement.threshold)")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color("AppAccent"))
            }
            Spacer(minLength: 0)
            if unlocked {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(Color("AppAccent"))
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color.black.opacity(0.18), radius: 8, x: 0, y: 4)
        )
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(unlocked ? Color("AppPrimary") : Color("AppTextSecondary").opacity(0.35))
                .frame(height: 3)
                .padding(.horizontal, 14)
        }
    }
}
