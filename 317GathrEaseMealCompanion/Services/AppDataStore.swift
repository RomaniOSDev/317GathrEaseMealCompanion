import Foundation
import Combine
import SwiftUI

final class AppDataStore: ObservableObject {
    private enum Keys {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let favoriteRecipes = "favoriteRecipes"
        static let lastViewedRecipeID = "lastViewedRecipeID"
        static let recipeSearchQuery = "recipeSearchQuery"
        static let recipesViewed = "recipesViewed"
        static let favouritesAdded = "favouritesAdded"
        static let groceryItems = "groceryItems"
        static let categories = "categories"
        static let timers = "timers"
        static let listsCompleted = "listsCompleted"
        static let streakDays = "streakDays"
        static let lastActiveDay = "lastActiveDay"
        static let unlockedAchievements = "unlockedAchievements"
        static let viewedRecipeIDs = "viewedRecipeIDs"
        static let dayActivities = "dayActivities"
        static let soundEnabled = "soundEnabled"
        static let hapticsEnabled = "hapticsEnabled"
        static let recipeNotes = "recipeNotes"
        static let cookingHistory = "cookingHistory"
        static let mealPlan = "mealPlan"
        static let filterTag = "filterTag"
        static let filterMaxMinutes = "filterMaxMinutes"
        static let filterFavoritesOnly = "filterFavoritesOnly"
    }

    @Published var hasCompletedOnboarding: Bool {
        didSet { defaults.set(hasCompletedOnboarding, forKey: Keys.hasCompletedOnboarding) }
    }

    @Published var favoriteRecipes: [String] {
        didSet { saveArray(favoriteRecipes, key: Keys.favoriteRecipes) }
    }

    @Published var lastViewedRecipeID: String {
        didSet { defaults.set(lastViewedRecipeID, forKey: Keys.lastViewedRecipeID) }
    }

    @Published var recipeSearchQuery: String {
        didSet { defaults.set(recipeSearchQuery, forKey: Keys.recipeSearchQuery) }
    }

    @Published var recipesViewed: Int {
        didSet { defaults.set(recipesViewed, forKey: Keys.recipesViewed) }
    }

    @Published var favouritesAdded: Int {
        didSet { defaults.set(favouritesAdded, forKey: Keys.favouritesAdded) }
    }

    @Published var groceryItems: [GroceryItem] {
        didSet { saveCodable(groceryItems, key: Keys.groceryItems) }
    }

    @Published var categories: [String] {
        didSet { saveArray(categories, key: Keys.categories) }
    }

    @Published var timers: [CulinaryTimer] {
        didSet { saveCodable(timers, key: Keys.timers) }
    }

    @Published var listsCompleted: Int {
        didSet { defaults.set(listsCompleted, forKey: Keys.listsCompleted) }
    }

    @Published var streakDays: Int {
        didSet { defaults.set(streakDays, forKey: Keys.streakDays) }
    }

    @Published var unlockedAchievements: [String] {
        didSet { saveArray(unlockedAchievements, key: Keys.unlockedAchievements) }
    }

    @Published var recipeNotes: [String: String] {
        didSet { saveCodable(recipeNotes, key: Keys.recipeNotes) }
    }

    @Published var cookingHistory: [CookingHistoryEntry] {
        didSet { saveCodable(cookingHistory, key: Keys.cookingHistory) }
    }

    @Published var mealPlan: [String: String] {
        didSet { saveCodable(mealPlan, key: Keys.mealPlan) }
    }

    @Published var filterTag: String {
        didSet { defaults.set(filterTag, forKey: Keys.filterTag) }
    }

    @Published var filterMaxMinutes: Int {
        didSet { defaults.set(filterMaxMinutes, forKey: Keys.filterMaxMinutes) }
    }

    @Published var filterFavoritesOnly: Bool {
        didSet { defaults.set(filterFavoritesOnly, forKey: Keys.filterFavoritesOnly) }
    }

    @Published var bannerAchievement: Achievement?
    @Published var bannerShake: CGFloat = 0
    @Published var selectedTab: Int = 0
    @Published var kitchenSegment: Int = 0
    @Published var dayActivities: [DayActivity]
    @Published var soundEnabled: Bool {
        didSet {
            defaults.set(soundEnabled, forKey: Keys.soundEnabled)
            Feedback.soundEnabled = soundEnabled
        }
    }
    @Published var hapticsEnabled: Bool {
        didSet {
            defaults.set(hapticsEnabled, forKey: Keys.hapticsEnabled)
            Feedback.hapticsEnabled = hapticsEnabled
        }
    }

    let recipes: [Recipe] = SeedRecipes.all

    private var viewedRecipeIDs: Set<String>
    private let defaults = UserDefaults.standard
    private var checklistSessionActive = false

    init() {
        hasCompletedOnboarding = defaults.bool(forKey: Keys.hasCompletedOnboarding)
        favoriteRecipes = Self.loadArray(key: Keys.favoriteRecipes)
        lastViewedRecipeID = defaults.string(forKey: Keys.lastViewedRecipeID) ?? ""
        recipeSearchQuery = defaults.string(forKey: Keys.recipeSearchQuery) ?? ""
        recipesViewed = defaults.integer(forKey: Keys.recipesViewed)
        favouritesAdded = defaults.integer(forKey: Keys.favouritesAdded)
        groceryItems = Self.loadCodable(key: Keys.groceryItems) ?? []
        let loadedCategories: [String] = Self.loadArray(key: Keys.categories)
        categories = loadedCategories.isEmpty
            ? GroceryCategory.allCases.map(\.rawValue)
            : loadedCategories
        timers = Self.loadCodable(key: Keys.timers) ?? []
        listsCompleted = defaults.integer(forKey: Keys.listsCompleted)
        streakDays = defaults.integer(forKey: Keys.streakDays)
        unlockedAchievements = Self.loadArray(key: Keys.unlockedAchievements)
        viewedRecipeIDs = Set(Self.loadArray(key: Keys.viewedRecipeIDs))
        dayActivities = Self.loadCodable(key: Keys.dayActivities) ?? []
        recipeNotes = Self.loadCodable(key: Keys.recipeNotes) ?? [:]
        cookingHistory = Self.loadCodable(key: Keys.cookingHistory) ?? []
        mealPlan = Self.loadCodable(key: Keys.mealPlan) ?? [:]
        filterTag = defaults.string(forKey: Keys.filterTag) ?? ""
        filterMaxMinutes = defaults.integer(forKey: Keys.filterMaxMinutes)
        filterFavoritesOnly = defaults.bool(forKey: Keys.filterFavoritesOnly)
        if defaults.object(forKey: Keys.soundEnabled) == nil {
            soundEnabled = true
        } else {
            soundEnabled = defaults.bool(forKey: Keys.soundEnabled)
        }
        if defaults.object(forKey: Keys.hapticsEnabled) == nil {
            hapticsEnabled = true
        } else {
            hapticsEnabled = defaults.bool(forKey: Keys.hapticsEnabled)
        }
        Feedback.soundEnabled = soundEnabled
        Feedback.hapticsEnabled = hapticsEnabled
        pauseAllTimers()
        recordActivity()
        evaluateAchievements(announce: false)
    }

    var availableTags: [String] {
        Array(Set(recipes.map(\.tag))).sorted()
    }

    var recentDayActivities: [DayActivity] {
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.dateFormat = "yyyy-MM-dd"
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<7).reversed().compactMap { offset -> DayActivity? in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let key = formatter.string(from: date)
            return dayActivities.first(where: { $0.day == key })
                ?? DayActivity(day: key, recipesViewed: 0, itemsChecked: 0, timersFinished: 0, favoritesAdded: 0)
        }
    }

    var groceryCategoryCounts: [(category: String, count: Int)] {
        let grouped = Dictionary(grouping: groceryItems, by: \.category)
        return grouped
            .map { (category: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
    }

    var recipeTagFavoriteCounts: [(tag: String, count: Int)] {
        let tags = favoriteRecipes.compactMap { id in recipes.first(where: { $0.id == id })?.tag }
        let grouped = Dictionary(grouping: tags, by: { $0 })
        return grouped
            .map { (tag: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
    }

    var filteredRecipes: [Recipe] {
        let query = recipeSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        return recipes.filter { recipe in
            if filterFavoritesOnly && !isFavorite(recipe.id) { return false }
            if !filterTag.isEmpty && recipe.tag != filterTag { return false }
            if filterMaxMinutes > 0 && recipe.cookMinutes > filterMaxMinutes { return false }
            guard !query.isEmpty else { return true }
            return recipe.title.localizedCaseInsensitiveContains(query)
                || recipe.summary.localizedCaseInsensitiveContains(query)
                || recipe.tag.localizedCaseInsensitiveContains(query)
                || recipe.ingredients.contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }

    var recentCookingHistory: [CookingHistoryEntry] {
        cookingHistory.sorted { $0.cookedAt > $1.cookedAt }
    }

    func recipe(for id: String) -> Recipe? {
        recipes.first { $0.id == id }
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
    }

    func isFavorite(_ id: String) -> Bool {
        favoriteRecipes.contains(id)
    }

    func toggleFavorite(_ id: String) {
        if let index = favoriteRecipes.firstIndex(of: id) {
            favoriteRecipes.remove(at: index)
        } else {
            favoriteRecipes.append(id)
            favouritesAdded += 1
            bumpToday(\.favoritesAdded)
            Feedback.lightHaptic()
            Feedback.playFavoriteSound()
            evaluateAchievements(announce: true)
        }
    }

    func markRecipeViewed(_ id: String) {
        lastViewedRecipeID = id
        if !viewedRecipeIDs.contains(id) {
            viewedRecipeIDs.insert(id)
            saveArray(Array(viewedRecipeIDs), key: Keys.viewedRecipeIDs)
        }
        recipesViewed += 1
        bumpToday(\.recipesViewed)
        evaluateAchievements(announce: true)
    }

    func note(for recipeID: String) -> String {
        recipeNotes[recipeID] ?? ""
    }

    func setNote(_ text: String, for recipeID: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            recipeNotes.removeValue(forKey: recipeID)
        } else {
            recipeNotes[recipeID] = trimmed
        }
    }

    func logCooking(recipeID: String) {
        cookingHistory.insert(CookingHistoryEntry(recipeID: recipeID), at: 0)
        if cookingHistory.count > 40 {
            cookingHistory = Array(cookingHistory.prefix(40))
        }
        Feedback.lightHaptic()
    }

    func lastCookedDate(for recipeID: String) -> Date? {
        cookingHistory.first(where: { $0.recipeID == recipeID })?.cookedAt
    }

    func mealRecipeID(for weekday: MealWeekday) -> String? {
        mealPlan[weekday.rawValue]
    }

    func setMeal(recipeID: String?, for weekday: MealWeekday) {
        if let recipeID {
            mealPlan[weekday.rawValue] = recipeID
        } else {
            mealPlan.removeValue(forKey: weekday.rawValue)
        }
    }

    func clearFilters() {
        filterTag = ""
        filterMaxMinutes = 0
        filterFavoritesOnly = false
    }

    func addIngredientsToChecklist(_ names: [String], buyToday: Bool = false) {
        for name in names {
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            let category = Self.guessCategory(for: trimmed).rawValue
            if !categories.contains(category) {
                categories.append(category)
            }
            if let index = groceryItems.firstIndex(where: { $0.name.compare(trimmed, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame }) {
                if buyToday {
                    groceryItems[index].buyToday = true
                }
                if groceryItems[index].completed {
                    groceryItems[index].completed = false
                }
            } else {
                groceryItems.append(GroceryItem(name: trimmed, category: category, buyToday: buyToday))
            }
        }
        selectedTab = 1
        kitchenSegment = 0
        Feedback.lightHaptic()
    }

    func addGroceryItem(name: String, categoryRaw: String, buyToday: Bool = false) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let category = categoryRaw.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolved = category.isEmpty ? GroceryCategory.other.rawValue : category
        if !categories.contains(resolved) {
            categories.append(resolved)
        }
        if let index = groceryItems.firstIndex(where: { $0.name.compare(trimmed, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame }) {
            groceryItems[index].buyToday = groceryItems[index].buyToday || buyToday
            groceryItems[index].completed = false
            return
        }
        groceryItems.append(GroceryItem(name: trimmed, category: resolved, buyToday: buyToday))
    }

    func toggleGroceryItem(_ id: UUID) {
        guard let index = groceryItems.firstIndex(where: { $0.id == id }) else { return }
        let wasCompleted = groceryItems[index].completed
        groceryItems[index].completed.toggle()
        let nowCompleted = groceryItems[index].completed

        if !wasCompleted && nowCompleted {
            bumpToday(\.itemsChecked)
            if !checklistSessionActive {
                checklistSessionActive = true
            }
            let remaining = groceryItems.filter { !$0.completed }
            if remaining.isEmpty && !groceryItems.isEmpty {
                listsCompleted += 1
                checklistSessionActive = false
                evaluateAchievements(announce: true)
            }
        }
    }

    func toggleBuyToday(_ id: UUID) {
        guard let index = groceryItems.firstIndex(where: { $0.id == id }) else { return }
        groceryItems[index].buyToday.toggle()
        Feedback.lightHaptic()
    }

    func deleteGroceryItem(_ id: UUID) {
        groceryItems.removeAll { $0.id == id }
    }

    func mergeDuplicateGroceryItems() {
        var merged: [GroceryItem] = []
        for item in groceryItems {
            if let index = merged.firstIndex(where: {
                $0.name.compare(item.name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
            }) {
                merged[index].completed = merged[index].completed && item.completed
                merged[index].buyToday = merged[index].buyToday || item.buyToday
                if merged[index].category == GroceryCategory.other.rawValue {
                    merged[index].category = item.category
                }
            } else {
                merged.append(item)
            }
        }
        groceryItems = merged
        Feedback.mediumHaptic()
    }

    func addCategory(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !categories.contains(trimmed) else { return }
        categories.append(trimmed)
    }

    func addTimer(name: String, minutes: Int, seconds: Int) {
        let total = max(1, minutes * 60 + seconds)
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        timers.append(CulinaryTimer(name: trimmed.isEmpty ? "Timer" : trimmed, durationSeconds: total))
    }

    func addTimerPreset(_ preset: TimerPreset) {
        addTimer(name: preset.name, minutes: preset.minutes, seconds: preset.seconds)
        Feedback.lightHaptic()
    }

    func updateTimer(id: UUID, name: String, minutes: Int, seconds: Int) {
        guard let index = timers.firstIndex(where: { $0.id == id }) else { return }
        let total = max(1, minutes * 60 + seconds)
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        timers[index].name = trimmed.isEmpty ? "Timer" : trimmed
        timers[index].durationSeconds = total
        timers[index].remainingSeconds = total
        timers[index].isRunning = false
        timers[index].lastTick = nil
    }

    func deleteTimer(_ id: UUID) {
        timers.removeAll { $0.id == id }
    }

    func toggleTimer(_ id: UUID) {
        guard let index = timers.firstIndex(where: { $0.id == id }) else { return }
        if timers[index].isRunning {
            timers[index].isRunning = false
            timers[index].lastTick = nil
        } else {
            if timers[index].remainingSeconds <= 0 {
                timers[index].remainingSeconds = timers[index].durationSeconds
            }
            timers[index].isRunning = true
            timers[index].lastTick = Date()
        }
    }

    func tickTimers(now: Date = Date()) {
        var finishedIDs: [UUID] = []
        for index in timers.indices {
            guard timers[index].isRunning, let last = timers[index].lastTick else { continue }
            let elapsed = Int(now.timeIntervalSince(last))
            guard elapsed > 0 else { continue }
            timers[index].remainingSeconds = max(0, timers[index].remainingSeconds - elapsed)
            timers[index].lastTick = now
            if timers[index].remainingSeconds == 0 {
                timers[index].isRunning = false
                timers[index].lastTick = nil
                finishedIDs.append(timers[index].id)
            }
        }
        if !finishedIDs.isEmpty {
            for _ in finishedIDs {
                bumpToday(\.timersFinished)
            }
            Feedback.mediumHaptic()
            Feedback.playTimerFinishSound()
        }
    }

    func pauseAllTimers() {
        for index in timers.indices where timers[index].isRunning {
            if let last = timers[index].lastTick {
                let elapsed = Int(Date().timeIntervalSince(last))
                timers[index].remainingSeconds = max(0, timers[index].remainingSeconds - elapsed)
            }
            timers[index].isRunning = false
            timers[index].lastTick = nil
        }
    }

    func sceneBecameActive() {
        recordActivity()
    }

    func sceneBecameInactive() {
        pauseAllTimers()
    }

    func resetAllData() {
        hasCompletedOnboarding = false
        favoriteRecipes = []
        lastViewedRecipeID = ""
        recipeSearchQuery = ""
        recipesViewed = 0
        favouritesAdded = 0
        groceryItems = []
        categories = GroceryCategory.allCases.map(\.rawValue)
        timers = []
        listsCompleted = 0
        streakDays = 0
        unlockedAchievements = []
        viewedRecipeIDs = []
        dayActivities = []
        recipeNotes = [:]
        cookingHistory = []
        mealPlan = [:]
        filterTag = ""
        filterMaxMinutes = 0
        filterFavoritesOnly = false
        saveArray([], key: Keys.viewedRecipeIDs)
        saveCodable(dayActivities, key: Keys.dayActivities)
        defaults.removeObject(forKey: Keys.lastActiveDay)
        bannerAchievement = nil
        selectedTab = 0
        kitchenSegment = 0
        checklistSessionActive = false
    }

    private func bumpToday(_ keyPath: WritableKeyPath<DayActivity, Int>) {
        let key = DayActivity.dayKey()
        if let index = dayActivities.firstIndex(where: { $0.day == key }) {
            dayActivities[index][keyPath: keyPath] += 1
        } else {
            var entry = DayActivity(day: key, recipesViewed: 0, itemsChecked: 0, timersFinished: 0, favoritesAdded: 0)
            entry[keyPath: keyPath] = 1
            dayActivities.append(entry)
        }
        pruneDayActivities()
        saveCodable(dayActivities, key: Keys.dayActivities)
    }

    private func pruneDayActivities() {
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.dateFormat = "yyyy-MM-dd"
        guard let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: Date()) else { return }
        let cutoffKey = formatter.string(from: cutoff)
        dayActivities.removeAll { $0.day < cutoffKey }
    }

    func isUnlocked(_ achievement: Achievement) -> Bool {
        unlockedAchievements.contains(achievement.id)
    }

    func progress(for achievement: Achievement) -> Int {
        switch achievement.thresholdKey {
        case "recipesViewed": return recipesViewed
        case "favouritesAdded": return favouritesAdded
        case "listsCompleted": return listsCompleted
        case "streakDays": return streakDays
        default: return 0
        }
    }

    private func recordActivity() {
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.dateFormat = "yyyy-MM-dd"
        let today = formatter.string(from: Date())
        let last = defaults.string(forKey: Keys.lastActiveDay)

        if last == today {
            return
        }

        if let last, let lastDate = formatter.date(from: last),
           let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()),
           formatter.string(from: yesterday) == formatter.string(from: lastDate) {
            streakDays += 1
        } else if last == nil {
            streakDays = max(streakDays, 1)
        } else {
            streakDays = 1
        }

        defaults.set(today, forKey: Keys.lastActiveDay)
        evaluateAchievements(announce: true)
    }

    private func evaluateAchievements(announce: Bool) {
        for achievement in AchievementCatalog.all {
            guard !unlockedAchievements.contains(achievement.id) else { continue }
            if progress(for: achievement) >= achievement.threshold {
                unlockedAchievements.append(achievement.id)
                if announce {
                    bannerAchievement = achievement
                    withAnimation(.default) {
                        bannerShake += 1
                    }
                    Feedback.mediumHaptic()
                }
            }
        }
    }

    private static func guessCategory(for name: String) -> GroceryCategory {
        let lower = name.lowercased()
        let produce = ["tomato", "spinach", "carrot", "pepper", "asparagus", "lemon", "lime", "basil", "dill", "cilantro", "mint", "onion", "garlic", "bok", "chive", "berry", "potato", "ginger", "parsley"]
        let dairy = ["butter", "cheese", "cheddar", "yogurt", "parmesan", "milk"]
        let pantry = ["pasta", "spaghetti", "rice", "oil", "salt", "pepper", "honey", "maple", "miso", "stock", "paste", "granola", "chickpea", "curry", "paprika", "thyme", "bay", "sesame", "chili", "pecan"]
        if produce.contains(where: { lower.contains($0) }) { return .produce }
        if dairy.contains(where: { lower.contains($0) }) { return .dairy }
        if pantry.contains(where: { lower.contains($0) }) { return .pantry }
        return .other
    }

    private func saveArray(_ value: [String], key: String) {
        defaults.set(value, forKey: key)
    }

    private func saveCodable<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            defaults.set(data, forKey: key)
        }
    }

    private static func loadArray(key: String) -> [String] {
        UserDefaults.standard.stringArray(forKey: key) ?? []
    }

    private static func loadCodable<T: Decodable>(key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}
