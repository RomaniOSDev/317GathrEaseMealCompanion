import SwiftUI

struct RecipesView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var selectedRecipe: Recipe?

    var body: some View {
        VStack(spacing: 0) {
            header
            searchBar
            filtersBar
            historyStrip

            if store.filteredRecipes.isEmpty {
                Spacer()
                EmptyStateView(
                    symbol: "magnifyingglass",
                    message: "No recipes match your search or filters."
                )
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(store.filteredRecipes) { recipe in
                            Button {
                                KeyboardDismiss.hide()
                                selectedRecipe = recipe
                            } label: {
                                RecipeCard(
                                    recipe: recipe,
                                    isFavorite: store.isFavorite(recipe.id),
                                    onFavorite: { store.toggleFavorite(recipe.id) }
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .padding(.bottom, 88)
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .kitchenScreenBackground()
        .dismissKeyboardOnTap()
        .sheet(item: $selectedRecipe) { recipe in
            RecipeDetailView(recipe: recipe)
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Recipe Inspirations")
                .font(.custom("Georgia", size: 30))
                .foregroundStyle(Color("AppTextPrimary"))
            Text("Warm ideas for your next kitchen session")
                .font(.system(size: 14, design: .rounded))
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color("AppAccent"))
            TextField("Search recipes", text: $store.recipeSearchQuery)
                .foregroundStyle(Color("AppTextPrimary"))
                .tint(Color("AppPrimary"))
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                .onSubmit { KeyboardDismiss.hide() }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color("AppSurface"))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color("AppAccent").opacity(0.35), lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    private var filtersBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(
                    title: "Favorites",
                    active: store.filterFavoritesOnly
                ) {
                    store.filterFavoritesOnly.toggle()
                }

                timeChip(title: "≤15m", minutes: 15)
                timeChip(title: "≤30m", minutes: 30)
                timeChip(title: "≤45m", minutes: 45)

                ForEach(store.availableTags, id: \.self) { tag in
                    filterChip(title: tag, active: store.filterTag == tag) {
                        store.filterTag = store.filterTag == tag ? "" : tag
                    }
                }

                if store.filterFavoritesOnly || !store.filterTag.isEmpty || store.filterMaxMinutes > 0 {
                    filterChip(title: "Clear", active: false) {
                        store.clearFilters()
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.bottom, 8)
    }

    private var historyStrip: some View {
        Group {
            if !store.recentCookingHistory.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Recently cooked")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color("AppTextSecondary"))
                        .padding(.horizontal, 16)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(store.recentCookingHistory.prefix(8)) { entry in
                                if let recipe = store.recipe(for: entry.recipeID) {
                                    Button {
                                        selectedRecipe = recipe
                                    } label: {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(recipe.title)
                                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                                .foregroundStyle(Color("AppTextPrimary"))
                                                .lineLimit(1)
                                            Text(relative(entry.cookedAt))
                                                .font(.system(size: 11, design: .rounded))
                                                .foregroundStyle(Color("AppAccent"))
                                        }
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 10)
                                        .frame(width: 150, alignment: .leading)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .fill(Color("AppSurface"))
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 6)
            }
        }
    }

    private func timeChip(title: String, minutes: Int) -> some View {
        filterChip(title: title, active: store.filterMaxMinutes == minutes) {
            store.filterMaxMinutes = store.filterMaxMinutes == minutes ? 0 : minutes
        }
    }

    private func filterChip(title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(Color("AppTextPrimary"))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    Capsule().fill(active ? Color("AppPrimary") : Color("AppSurface"))
                )
        }
        .buttonStyle(.plain)
    }

    private func relative(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
