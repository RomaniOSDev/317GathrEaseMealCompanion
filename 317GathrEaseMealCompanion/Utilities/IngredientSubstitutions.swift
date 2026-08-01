import Foundation

enum IngredientSubstitutions {
    private static let pairs: [(String, [String])] = [
        ("yogurt", ["sour cream", "skyr", "coconut yogurt"]),
        ("sour cream", ["greek yogurt", "crème fraîche"]),
        ("butter", ["olive oil", "ghee", "coconut oil"]),
        ("milk", ["oat milk", "almond milk", "soy milk"]),
        ("cream", ["coconut cream", "evaporated milk"]),
        ("parmesan", ["pecorino", "nutritional yeast"]),
        ("cheddar", ["monterey jack", "gouda"]),
        ("honey", ["maple syrup", "agave"]),
        ("maple syrup", ["honey", "brown sugar"]),
        ("rice", ["quinoa", "cauliflower rice"]),
        ("pasta", ["zucchini noodles", "rice noodles"]),
        ("spaghetti", ["linguine", "zucchini noodles"]),
        ("chicken", ["turkey", "tofu"]),
        ("beef", ["mushrooms", "lentils"]),
        ("shrimp", ["scallops", "firm tofu"]),
        ("salmon", ["trout", "arctic char"]),
        ("egg", ["flax egg", "aquafaba"]),
        ("garlic", ["garlic powder", "shallot"]),
        ("lemon", ["lime", "white wine vinegar"]),
        ("cilantro", ["parsley", "basil"]),
        ("basil", ["oregano", "parsley"]),
        ("spinach", ["kale", "swiss chard"]),
        ("chickpea", ["white beans", "lentils"]),
        ("coconut milk", ["cream + water", "oat cream"])
    ]

    static func suggestions(for ingredient: String) -> [String] {
        let lower = ingredient.lowercased()
        var results: [String] = []
        for (key, swaps) in pairs where lower.contains(key) {
            for swap in swaps where !lower.contains(swap.lowercased()) {
                if !results.contains(swap) {
                    results.append(swap)
                }
            }
        }
        return Array(results.prefix(3))
    }
}
