import SwiftUI

extension View {
    func kitchenScreenBackground() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                ZStack {
                    Color("AppBackground")
                    Image("bgKitchen")
                        .resizable()
                        .scaledToFill()
                        .opacity(0.28)
                    Color.black.opacity(0.42)
                }
                .clipped()
                .ignoresSafeArea()
            }
    }
}
