import SwiftUI

struct KitchenDockTabBar: View {
    @Binding var selectedTab: Int

    private let items: [(title: String, symbol: String)] = [
        ("Recipes", "fork.knife"),
        ("Kitchen", "flame.fill"),
        ("Badges", "rosette"),
        ("Settings", "gearshape.fill")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { index in
                Button {
                    selectedTab = index
                    Feedback.lightHaptic()
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: items[index].symbol)
                            .font(.system(size: 20, weight: selectedTab == index ? .bold : .regular))
                            .symbolRenderingMode(.hierarchical)
                        Text(items[index].title)
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(selectedTab == index ? Color("AppPrimary") : Color("AppTextSecondary"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(selectedTab == index ? Color("AppBackground").opacity(0.55) : Color.clear)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color.black.opacity(0.28), radius: 14, x: 0, y: -2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color("AppAccent").opacity(0.35), lineWidth: 1)
        )
        .padding(.horizontal, 14)
        .padding(.bottom, 8)
    }
}
