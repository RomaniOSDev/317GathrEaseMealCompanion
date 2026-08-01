import SwiftUI

struct MealPlannerView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var pickingWeekday: MealWeekday?
    @State private var cookRecipe: Recipe?

    var body: some View {
        VStack(spacing: 0) {
            if store.mealPlan.isEmpty {
                EmptyStateView(
                    symbol: "calendar",
                    message: "Plan meals for each day of the week. Tap a day to assign a recipe."
                )
            }

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(MealWeekday.allCases) { day in
                        dayRow(day)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .padding(.bottom, 20)
            }
        }
        .sheet(item: $pickingWeekday) { day in
            recipePicker(for: day)
                .preferredColorScheme(.dark)
        }
        .sheet(item: $cookRecipe) { recipe in
            RecipeDetailView(recipe: recipe)
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }

    private func dayRow(_ day: MealWeekday) -> some View {
        let recipeID = store.mealRecipeID(for: day)
        let recipe = recipeID.flatMap { store.recipe(for: $0) }

        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(day.title)
                    .font(.custom("Georgia", size: 18))
                    .foregroundStyle(Color("AppTextPrimary"))
                if let recipe {
                    Text(recipe.title)
                        .font(.system(size: 14, design: .rounded))
                        .foregroundStyle(Color("AppTextSecondary"))
                        .lineLimit(1)
                } else {
                    Text("No meal planned")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundStyle(Color("AppTextSecondary").opacity(0.8))
                }
            }
            Spacer()
            if recipe != nil {
                Button {
                    cookRecipe = recipe
                } label: {
                    Image(systemName: "book.fill")
                        .foregroundStyle(Color("AppPrimary"))
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color("AppBackground").opacity(0.55)))
                }
                .buttonStyle(.plain)
            }
            Button {
                pickingWeekday = day
            } label: {
                Text(recipe == nil ? "Add" : "Change")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color("AppPrimary")))
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("AppSurface"))
        )
    }

    private func recipePicker(for day: MealWeekday) -> some View {
        NavigationStack {
            List {
                if store.mealRecipeID(for: day) != nil {
                    Button(role: .destructive) {
                        store.setMeal(recipeID: nil, for: day)
                        pickingWeekday = nil
                    } label: {
                        Label("Clear day", systemImage: "trash")
                    }
                    .listRowBackground(Color("AppSurface"))
                }

                ForEach(store.recipes) { recipe in
                    Button {
                        store.setMeal(recipeID: recipe.id, for: day)
                        pickingWeekday = nil
                        Feedback.lightHaptic()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(recipe.title)
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundStyle(Color("AppTextPrimary"))
                                Text("\(recipe.cookMinutes) min · \(recipe.tag)")
                                    .font(.system(size: 12, design: .rounded))
                                    .foregroundStyle(Color("AppTextSecondary"))
                            }
                            Spacer()
                            if store.mealRecipeID(for: day) == recipe.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color("AppPrimary"))
                            }
                        }
                    }
                    .listRowBackground(Color("AppSurface").opacity(0.92))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
            .navigationTitle(day.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { pickingWeekday = nil }
                        .foregroundStyle(Color("AppAccent"))
                }
            }
            .toolbarBackground(Color("AppSurface"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}
