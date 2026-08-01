import Foundation
import Combine

final class KitchenViewModel: ObservableObject {
    @Published var newItemName = ""
    @Published var selectedCategory = GroceryCategory.produce.rawValue
    @Published var newItemBuyToday = false
    @Published var newCategoryName = ""
    @Published var showAddItem = false
    @Published var showAddCategory = false

    @Published var timerName = ""
    @Published var timerMinutes = 5
    @Published var timerSeconds = 0
    @Published var editingTimerID: UUID?
    @Published var showTimerSheet = false

    func prepareNewTimer() {
        editingTimerID = nil
        timerName = ""
        timerMinutes = 5
        timerSeconds = 0
        showTimerSheet = true
    }

    func prepareEditTimer(_ timer: CulinaryTimer) {
        editingTimerID = timer.id
        timerName = timer.name
        timerMinutes = timer.durationSeconds / 60
        timerSeconds = timer.durationSeconds % 60
        showTimerSheet = true
    }

    func resetItemForm() {
        newItemName = ""
        selectedCategory = GroceryCategory.produce.rawValue
        newItemBuyToday = false
    }
}
