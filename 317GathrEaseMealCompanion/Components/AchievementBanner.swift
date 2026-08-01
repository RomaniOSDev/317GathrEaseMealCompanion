import SwiftUI

struct AchievementBanner: View {
    let achievement: Achievement
    let shake: CGFloat

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: achievement.symbolName)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color("AppPrimary"))
                .frame(width: 40, height: 40)
                .background(Circle().fill(Color("AppBackground").opacity(0.55)))

            VStack(alignment: .leading, spacing: 2) {
                Text("Achievement Unlocked")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color("AppAccent"))
                Text(achievement.title)
                    .font(.custom("Georgia", size: 17))
                    .foregroundStyle(Color("AppTextPrimary"))
            }
            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color.black.opacity(0.25), radius: 12, x: 0, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color("AppPrimary").opacity(0.7), lineWidth: 1.5)
        )
        .padding(.horizontal, 16)
        .modifier(ShakeEffect(animatableData: shake))
    }
}
