import Foundation

struct CookingHistoryEntry: Identifiable, Codable, Equatable {
    var id: UUID
    var recipeID: String
    var cookedAt: Date

    init(id: UUID = UUID(), recipeID: String, cookedAt: Date = Date()) {
        self.id = id
        self.recipeID = recipeID
        self.cookedAt = cookedAt
    }
}
