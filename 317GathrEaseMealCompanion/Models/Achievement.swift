import Foundation

struct Achievement: Identifiable, Equatable {
    let id: String
    let title: String
    let detail: String
    let symbolName: String
    let thresholdKey: String
    let threshold: Int
}

enum AchievementCatalog {
    static let all: [Achievement] = [
        Achievement(id: "a1", title: "First Glance", detail: "View your first recipe.", symbolName: "eye.fill", thresholdKey: "recipesViewed", threshold: 1),
        Achievement(id: "a2", title: "Frequent Explorer", detail: "Browse 10 recipes.", symbolName: "binoculars.fill", thresholdKey: "recipesViewed", threshold: 10),
        Achievement(id: "a3", title: "Recipe Savant", detail: "Browse 50 recipes.", symbolName: "books.vertical.fill", thresholdKey: "recipesViewed", threshold: 50),
        Achievement(id: "a4", title: "#Foodie", detail: "Favorite your first recipe.", symbolName: "heart.fill", thresholdKey: "favouritesAdded", threshold: 1),
        Achievement(id: "a5", title: "#ChefStatus", detail: "Favorite 10 recipes.", symbolName: "star.fill", thresholdKey: "favouritesAdded", threshold: 10),
        Achievement(id: "a6", title: "Active User", detail: "Complete 10 checklist sessions.", symbolName: "checkmark.circle.fill", thresholdKey: "listsCompleted", threshold: 10),
        Achievement(id: "a7", title: "Dedicated User", detail: "Complete 50 checklist sessions.", symbolName: "flame.fill", thresholdKey: "listsCompleted", threshold: 50),
        Achievement(id: "a8", title: "Three-Day Streak", detail: "Use the app 3 days in a row.", symbolName: "calendar", thresholdKey: "streakDays", threshold: 3)
    ]
}
