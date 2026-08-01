import Foundation
import SwiftUI

struct Recipe: Identifiable, Codable, Equatable {
    let id: String
    var title: String
    var summary: String
    var cookMinutes: Int
    var servings: Int
    var ingredients: [String]
    var steps: [String]
    var tag: String
    var imageName: String
    var symbolName: String
    var hueDegrees: Double
    var saturation: Double
    var brightness: Double
    var tintRed: Double
    var tintGreen: Double
    var tintBlue: Double

    var tintColor: Color {
        Color(red: tintRed, green: tintGreen, blue: tintBlue)
    }
}

struct SeedRecipes {
    static let all: [Recipe] = [
        Recipe(
            id: "r1",
            title: "Herb Butter Salmon",
            summary: "Flaky salmon with lemon herb butter and charred greens.",
            cookMinutes: 25,
            servings: 2,
            ingredients: ["Salmon fillets", "Butter", "Lemon", "Dill", "Garlic", "Asparagus", "Salt", "Pepper"],
            steps: [
                "Pat salmon dry and season with salt and pepper.",
                "Melt butter with garlic, lemon zest, and dill.",
                "Sear salmon skin-side down until crisp.",
                "Spoon herb butter over fillets and rest briefly.",
                "Serve with roasted asparagus."
            ],
            tag: "Seafood",
            imageName: "bannerRecipe",
            symbolName: "fish.fill",
            hueDegrees: 0,
            saturation: 1.05,
            brightness: 0.02,
            tintRed: 0.15, tintGreen: 0.45, tintBlue: 0.55
        ),
        Recipe(
            id: "r2",
            title: "Garden Tomato Pasta",
            summary: "Bright cherry tomatoes tossed with garlic olive oil and basil.",
            cookMinutes: 20,
            servings: 3,
            ingredients: ["Spaghetti", "Cherry tomatoes", "Garlic", "Olive oil", "Basil", "Parmesan", "Chili flakes"],
            steps: [
                "Boil pasta until al dente.",
                "Sauté garlic in olive oil until fragrant.",
                "Burst cherry tomatoes in the pan.",
                "Toss pasta with sauce, basil, and cheese.",
                "Finish with chili flakes."
            ],
            tag: "Pasta",
            imageName: "bannerTimer",
            symbolName: "fork.knife",
            hueDegrees: 28,
            saturation: 1.15,
            brightness: -0.02,
            tintRed: 0.72, tintGreen: 0.22, tintBlue: 0.18
        ),
        Recipe(
            id: "r3",
            title: "Crispy Chicken Thighs",
            summary: "Oven-roasted thighs with paprika rub and honey glaze.",
            cookMinutes: 40,
            servings: 4,
            ingredients: ["Chicken thighs", "Paprika", "Honey", "Garlic powder", "Olive oil", "Salt", "Thyme"],
            steps: [
                "Preheat oven to 425°F.",
                "Rub thighs with oil, paprika, garlic, and salt.",
                "Roast until skin is deep golden.",
                "Brush with honey and thyme.",
                "Rest five minutes before serving."
            ],
            tag: "Poultry",
            imageName: "artChef",
            symbolName: "bird.fill",
            hueDegrees: 340,
            saturation: 1.1,
            brightness: 0.0,
            tintRed: 0.65, tintGreen: 0.35, tintBlue: 0.12
        ),
        Recipe(
            id: "r4",
            title: "Sunrise Veggie Omelette",
            summary: "Fluffy eggs folded around peppers, spinach, and cheddar.",
            cookMinutes: 15,
            servings: 1,
            ingredients: ["Eggs", "Bell pepper", "Spinach", "Cheddar", "Butter", "Salt", "Chives"],
            steps: [
                "Whisk eggs with a pinch of salt.",
                "Sauté pepper and spinach in butter.",
                "Pour eggs and cook until just set.",
                "Add cheddar and fold omelette.",
                "Top with chives."
            ],
            tag: "Breakfast",
            imageName: "bgKitchen",
            symbolName: "sun.max.fill",
            hueDegrees: 45,
            saturation: 1.2,
            brightness: 0.05,
            tintRed: 0.85, tintGreen: 0.55, tintBlue: 0.15
        ),
        Recipe(
            id: "r5",
            title: "Coconut Curry Bowl",
            summary: "Creamy coconut curry with chickpeas and warm rice.",
            cookMinutes: 30,
            servings: 4,
            ingredients: ["Chickpeas", "Coconut milk", "Curry paste", "Onion", "Spinach", "Rice", "Lime", "Cilantro"],
            steps: [
                "Simmer onion with curry paste.",
                "Add chickpeas and coconut milk.",
                "Cook until thickened.",
                "Stir in spinach and lime.",
                "Serve over rice with cilantro."
            ],
            tag: "Vegetarian",
            imageName: "bannerRecipe",
            symbolName: "leaf.fill",
            hueDegrees: 90,
            saturation: 1.25,
            brightness: -0.04,
            tintRed: 0.20, tintGreen: 0.55, tintBlue: 0.28
        ),
        Recipe(
            id: "r6",
            title: "Maple Glazed Carrots",
            summary: "Roasted carrots finished with maple and toasted pecans.",
            cookMinutes: 28,
            servings: 4,
            ingredients: ["Carrots", "Maple syrup", "Butter", "Pecans", "Salt", "Black pepper"],
            steps: [
                "Toss carrots with butter, salt, and pepper.",
                "Roast until tender and caramelized.",
                "Drizzle with maple syrup.",
                "Scatter toasted pecans.",
                "Serve warm."
            ],
            tag: "Sides",
            imageName: "bannerTimer",
            symbolName: "leaf.circle.fill",
            hueDegrees: 18,
            saturation: 1.3,
            brightness: 0.03,
            tintRed: 0.90, tintGreen: 0.42, tintBlue: 0.12
        ),
        Recipe(
            id: "r7",
            title: "Lemon Garlic Shrimp",
            summary: "Quick skillet shrimp with citrus, garlic, and parsley.",
            cookMinutes: 12,
            servings: 2,
            ingredients: ["Shrimp", "Garlic", "Lemon", "Butter", "Parsley", "Chili flakes", "Salt"],
            steps: [
                "Pat shrimp dry and season.",
                "Sauté garlic in butter.",
                "Cook shrimp until pink.",
                "Add lemon juice and chili flakes.",
                "Finish with parsley."
            ],
            tag: "Seafood",
            imageName: "artChef",
            symbolName: "drop.fill",
            hueDegrees: 195,
            saturation: 1.1,
            brightness: 0.01,
            tintRed: 0.10, tintGreen: 0.55, tintBlue: 0.65
        ),
        Recipe(
            id: "r8",
            title: "Rustic Beef Stew",
            summary: "Slow-simmered beef with root vegetables and herbs.",
            cookMinutes: 90,
            servings: 6,
            ingredients: ["Beef chuck", "Carrots", "Potatoes", "Onion", "Beef stock", "Tomato paste", "Bay leaf", "Thyme"],
            steps: [
                "Brown beef cubes in batches.",
                "Sauté onion and tomato paste.",
                "Add stock, herbs, and beef.",
                "Simmer until beef is tender.",
                "Add carrots and potatoes to finish."
            ],
            tag: "Comfort",
            imageName: "bgKitchen",
            symbolName: "flame.fill",
            hueDegrees: 320,
            saturation: 1.05,
            brightness: -0.06,
            tintRed: 0.45, tintGreen: 0.18, tintBlue: 0.12
        ),
        Recipe(
            id: "r9",
            title: "Berry Yogurt Parfait",
            summary: "Layers of yogurt, honey, berries, and crunchy granola.",
            cookMinutes: 8,
            servings: 2,
            ingredients: ["Greek yogurt", "Mixed berries", "Granola", "Honey", "Mint"],
            steps: [
                "Spoon yogurt into glasses.",
                "Add a layer of berries.",
                "Sprinkle granola.",
                "Drizzle honey.",
                "Garnish with mint."
            ],
            tag: "Breakfast",
            imageName: "bannerRecipe",
            symbolName: "heart.circle.fill",
            hueDegrees: 300,
            saturation: 1.2,
            brightness: 0.04,
            tintRed: 0.70, tintGreen: 0.22, tintBlue: 0.45
        ),
        Recipe(
            id: "r10",
            title: "Miso Ginger Broth",
            summary: "Silken tofu and greens in a fragrant miso broth.",
            cookMinutes: 22,
            servings: 3,
            ingredients: ["Miso paste", "Ginger", "Garlic", "Silken tofu", "Bok choy", "Green onions", "Sesame oil"],
            steps: [
                "Simmer ginger and garlic in water.",
                "Whisk in miso off the heat.",
                "Add tofu and bok choy gently.",
                "Warm through without boiling.",
                "Finish with sesame oil and green onions."
            ],
            tag: "Soup",
            imageName: "bannerTimer",
            symbolName: "cup.and.saucer.fill",
            hueDegrees: 140,
            saturation: 0.95,
            brightness: -0.03,
            tintRed: 0.25, tintGreen: 0.40, tintBlue: 0.35
        )
    ]
}
