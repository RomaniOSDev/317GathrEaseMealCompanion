import Foundation

enum MealWeekday: String, CaseIterable, Identifiable, Codable {
    case monday, tuesday, wednesday, thursday, friday, saturday, sunday

    var id: String { rawValue }

    var title: String {
        switch self {
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        case .sunday: return "Sunday"
        }
    }

    var shortTitle: String {
        String(title.prefix(3))
    }
}

struct MealPlanSlot: Identifiable, Codable, Equatable {
    var id: String { weekday.rawValue }
    var weekday: MealWeekday
    var recipeID: String?
}
