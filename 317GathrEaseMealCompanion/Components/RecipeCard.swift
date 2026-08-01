import SwiftUI

struct RecipeCard: View {
    let recipe: Recipe
    let isFavorite: Bool
    let onFavorite: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            RecipeHeroImage(recipe: recipe, height: 128)
                .overlay(alignment: .topTrailing) {
                    Button(action: onFavorite) {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(isFavorite ? Color("AppPrimary") : Color("AppTextPrimary"))
                            .padding(10)
                            .background(Circle().fill(Color("AppSurface").opacity(0.88)))
                    }
                    .buttonStyle(.plain)
                    .padding(10)
                }

            VStack(alignment: .leading, spacing: 8) {
                Text(recipe.title)
                    .font(.custom("Georgia", size: 20))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(recipe.summary)
                    .font(.system(size: 14, design: .rounded))
                    .foregroundStyle(Color("AppTextSecondary"))
                    .lineLimit(2)
                HStack(spacing: 12) {
                    Label("\(recipe.cookMinutes) min", systemImage: "clock")
                    Label("\(recipe.servings) servings", systemImage: "person.2")
                    Spacer()
                    Text(recipe.tag)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color("AppPrimary"))
                }
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(14)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(recipe.tintColor)
                    .frame(height: 3)
                    .padding(.horizontal, 14)
            }
        }
        .background(Color("AppSurface"))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.black.opacity(0.22), radius: 10, x: 0, y: 6)
    }
}
