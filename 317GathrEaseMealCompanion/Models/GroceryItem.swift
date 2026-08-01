import Foundation

enum GroceryCategory: String, Codable, CaseIterable, Identifiable {
    case produce = "Produce"
    case dairy = "Dairy"
    case pantry = "Pantry"
    case other = "Other"

    var id: String { rawValue }
}

struct GroceryItem: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var category: String
    var completed: Bool
    var buyToday: Bool

    enum CodingKeys: String, CodingKey {
        case id, name, category, completed, buyToday
    }

    init(id: UUID = UUID(), name: String, category: String, completed: Bool = false, buyToday: Bool = false) {
        self.id = id
        self.name = name
        self.category = category
        self.completed = completed
        self.buyToday = buyToday
    }

    init(id: UUID = UUID(), name: String, category: GroceryCategory, completed: Bool = false, buyToday: Bool = false) {
        self.init(id: id, name: name, category: category.rawValue, completed: completed, buyToday: buyToday)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        category = try container.decode(String.self, forKey: .category)
        completed = try container.decodeIfPresent(Bool.self, forKey: .completed) ?? false
        buyToday = try container.decodeIfPresent(Bool.self, forKey: .buyToday) ?? false
    }
}
