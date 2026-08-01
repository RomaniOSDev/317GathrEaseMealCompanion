import SwiftUI

struct RecipeDetailView: View {
    @EnvironmentObject private var store: AppDataStore
    let recipe: Recipe
    @Environment(\.dismiss) private var dismiss

    @State private var servings: Int
    @State private var noteText: String
    @State private var showCooking = false

    init(recipe: Recipe) {
        self.recipe = recipe
        _servings = State(initialValue: recipe.servings)
        _noteText = State(initialValue: "")
    }

    private var scaledIngredients: [String] {
        recipe.ingredients.map {
            IngredientScaler.scale($0, from: recipe.servings, to: servings)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    RecipeHeroImage(recipe: recipe, height: 210)
                        .overlay(alignment: .bottomLeading) {
                            Text(recipe.tag)
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundStyle(Color("AppTextPrimary"))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(recipe.tintColor.opacity(0.92))
                                .clipShape(Capsule())
                                .padding(14)
                        }

                    VStack(alignment: .leading, spacing: 10) {
                        Text(recipe.title)
                            .font(.custom("Georgia", size: 28))
                            .foregroundStyle(Color("AppTextPrimary"))
                        Text(recipe.summary)
                            .font(.system(size: 15, design: .rounded))
                            .foregroundStyle(Color("AppTextSecondary"))
                        HStack(spacing: 16) {
                            Label("\(recipe.cookMinutes) min", systemImage: "clock")
                            Label("\(servings) servings", systemImage: "person.2")
                        }
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(Color("AppAccent"))

                        if let cooked = store.lastCookedDate(for: recipe.id) {
                            Text("Last cooked \(relativeCooked(cooked))")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundStyle(Color("AppPrimary"))
                        }
                    }
                    .padding(.horizontal, 16)

                    servingsCard
                    ingredientsCard
                    substitutionsCard
                    stepsCard
                    notesCard
                    planCard
                    actionsCard
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .kitchenScreenBackground()
            .dismissKeyboardOnTap()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(Color("AppAccent"))
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        store.toggleFavorite(recipe.id)
                    } label: {
                        Image(systemName: store.isFavorite(recipe.id) ? "heart.fill" : "heart")
                            .foregroundStyle(Color("AppPrimary"))
                    }
                }
            }
            .fullScreenCover(isPresented: $showCooking) {
                CookingModeView(recipe: recipe)
                    .environmentObject(store)
            }
        }
        .onAppear {
            store.markRecipeViewed(recipe.id)
            noteText = store.note(for: recipe.id)
        }
        .onChange(of: noteText) { value in
            store.setNote(value, for: recipe.id)
        }
    }

    private var servingsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Servings")
                .font(.custom("Georgia", size: 20))
                .foregroundStyle(Color("AppTextPrimary"))
            Picker("Servings", selection: $servings) {
                Text("1").tag(1)
                Text("2").tag(2)
                Text("4").tag(4)
                Text("6").tag(6)
            }
            .pickerStyle(.segmented)
            Text("Ingredients scale from base \(recipe.servings) servings.")
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .padding(.horizontal, 16)
    }

    private var ingredientsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Ingredients")
                .font(.custom("Georgia", size: 20))
                .foregroundStyle(Color("AppTextPrimary"))
            FlowChips(items: scaledIngredients)
        }
        .padding(.horizontal, 16)
    }

    private var substitutionsCard: some View {
        let rows = recipe.ingredients.compactMap { ingredient -> (String, [String])? in
            let swaps = IngredientSubstitutions.suggestions(for: ingredient)
            return swaps.isEmpty ? nil : (ingredient, swaps)
        }
        return Group {
            if !rows.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Smart swaps")
                        .font(.custom("Georgia", size: 20))
                        .foregroundStyle(Color("AppTextPrimary"))
                    ForEach(rows, id: \.0) { row in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(row.0)
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color("AppTextPrimary"))
                            Text(row.1.joined(separator: " · "))
                                .font(.system(size: 13, design: .rounded))
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color("AppSurface"))
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private var stepsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Steps")
                .font(.custom("Georgia", size: 20))
                .foregroundStyle(Color("AppTextPrimary"))
            ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(Color("AppPrimary")))
                    Text(step)
                        .font(.system(size: 15, design: .rounded))
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Your notes")
                .font(.custom("Georgia", size: 20))
                .foregroundStyle(Color("AppTextPrimary"))
            TextField("Less salt, swap cream, etc.", text: $noteText, axis: .vertical)
                .lineLimit(3...6)
                .foregroundStyle(Color("AppTextPrimary"))
                .tint(Color("AppPrimary"))
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color("AppSurface"))
                )
        }
        .padding(.horizontal, 16)
    }

    private var planCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Add to meal plan")
                .font(.custom("Georgia", size: 20))
                .foregroundStyle(Color("AppTextPrimary"))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(MealWeekday.allCases) { day in
                        let selected = store.mealRecipeID(for: day) == recipe.id
                        Button {
                            if selected {
                                store.setMeal(recipeID: nil, for: day)
                            } else {
                                store.setMeal(recipeID: recipe.id, for: day)
                            }
                            Feedback.lightHaptic()
                        } label: {
                            Text(day.shortTitle)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color("AppTextPrimary"))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule().fill(selected ? Color("AppPrimary") : Color("AppSurface"))
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private var actionsCard: some View {
        VStack(spacing: 10) {
            Button {
                showCooking = true
            } label: {
                Label("Start cooking mode", systemImage: "flame.fill")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color("AppPrimary"))
                    )
            }

            Button {
                store.addIngredientsToChecklist(scaledIngredients)
                dismiss()
            } label: {
                Label("Add ingredients to checklist", systemImage: "cart.badge.plus")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color("AppSurface"))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color("AppAccent").opacity(0.5), lineWidth: 1)
                    )
            }

            Button {
                store.logCooking(recipeID: recipe.id)
            } label: {
                Label("Mark as cooked", systemImage: "checkmark.seal.fill")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color("AppSurface"))
                    )
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 28)
    }

    private func relativeCooked(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

private struct FlowChips: View {
    let items: [String]

    var body: some View {
        FlexibleChipLayout(spacing: 8) {
            ForEach(items, id: \.self) { item in
                IngredientChip(text: item)
            }
        }
    }
}

private struct FlexibleChipLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }
        return CGSize(width: maxWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
