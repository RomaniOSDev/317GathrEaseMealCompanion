import Foundation

struct DayActivity: Identifiable, Codable, Equatable {
    var id: String { day }
    var day: String
    var recipesViewed: Int
    var itemsChecked: Int
    var timersFinished: Int
    var favoritesAdded: Int

    var totalActions: Int {
        recipesViewed + itemsChecked + timersFinished + favoritesAdded
    }

    static func dayKey(for date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
