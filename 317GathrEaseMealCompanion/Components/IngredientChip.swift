import SwiftUI

struct IngredientChip: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .medium, design: .rounded))
            .foregroundStyle(Color("AppTextPrimary"))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color("AppSurface").opacity(0.92))
            )
            .overlay(
                Capsule()
                    .stroke(Color("AppAccent").opacity(0.55), lineWidth: 1)
            )
    }
}
