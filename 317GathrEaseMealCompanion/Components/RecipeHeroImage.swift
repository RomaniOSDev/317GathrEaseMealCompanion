import SwiftUI

struct RecipeHeroImage: View {
    let recipe: Recipe
    var height: CGFloat = 128

    var body: some View {
        ZStack {
            Image(recipe.imageName)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .clipped()
                .hueRotation(.degrees(recipe.hueDegrees))
                .saturation(recipe.saturation)
                .brightness(recipe.brightness)

            LinearGradient(
                colors: [
                    recipe.tintColor.opacity(0.55),
                    recipe.tintColor.opacity(0.15),
                    Color.black.opacity(0.45)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: recipe.symbolName)
                .font(.system(size: height > 160 ? 54 : 36, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.88))
                .shadow(color: .black.opacity(0.35), radius: 6, x: 0, y: 2)
        }
        .frame(height: height)
        .clipped()
    }
}
