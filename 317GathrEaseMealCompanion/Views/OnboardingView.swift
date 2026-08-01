import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var page = 0

    private let pages: [(title: String, body: String, symbol: String, image: String, hue: Double)] = [
        ("Start Cooking", "Learn how to modify recipes easily.", "fork.knife.circle.fill", "artChef", 0),
        ("Modify Recipes", "Tap to adjust ingredients based on your needs.", "slider.horizontal.3", "bannerRecipe", 35),
        ("Plan Your Meals", "Select a recipe and start planning your week's meals.", "calendar.badge.clock", "bannerTimer", 160)
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                ForEach(pages.indices, id: \.self) { index in
                    VStack(spacing: 22) {
                        Spacer(minLength: 24)
                        Image(pages[index].image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 220)
                            .hueRotation(.degrees(pages[index].hue))
                            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                            .shadow(color: Color.black.opacity(0.25), radius: 16, x: 0, y: 8)
                            .padding(.horizontal, 28)

                        Image(systemName: pages[index].symbol)
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundStyle(Color("AppPrimary"))

                        Text(pages[index].title)
                            .font(.custom("Georgia", size: 32))
                            .foregroundStyle(Color("AppTextPrimary"))
                            .multilineTextAlignment(.center)

                        Text(pages[index].body)
                            .font(.system(size: 17, design: .rounded))
                            .foregroundStyle(Color("AppTextSecondary"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)

                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            Button {
                if page < pages.count - 1 {
                    withAnimation { page += 1 }
                } else {
                    store.completeOnboarding()
                }
            } label: {
                Text(page < pages.count - 1 ? "Continue" : "Let's Cook")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color("AppPrimary"))
                    )
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .kitchenScreenBackground()
    }
}
