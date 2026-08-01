import SwiftUI

struct EmptyStateView: View {
    let symbol: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: symbol)
                .font(.system(size: 44, weight: .medium))
                .foregroundStyle(Color("AppAccent"))
            Text(message)
                .font(.custom("Georgia", size: 17))
                .multilineTextAlignment(.center)
                .foregroundStyle(Color("AppTextSecondary"))
                .padding(.horizontal, 28)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
}
