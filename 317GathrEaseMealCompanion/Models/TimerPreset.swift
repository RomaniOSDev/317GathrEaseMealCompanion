import Foundation

struct TimerPreset: Identifiable, Equatable {
    let id: String
    let name: String
    let minutes: Int
    let seconds: Int

    var totalSeconds: Int { minutes * 60 + seconds }

    static let all: [TimerPreset] = [
        TimerPreset(id: "soft-boil", name: "Soft boil", minutes: 6, seconds: 0),
        TimerPreset(id: "hard-boil", name: "Hard boil", minutes: 10, seconds: 0),
        TimerPreset(id: "pasta", name: "Pasta al dente", minutes: 8, seconds: 0),
        TimerPreset(id: "rice", name: "Rice simmer", minutes: 18, seconds: 0),
        TimerPreset(id: "rest-meat", name: "Rest meat", minutes: 10, seconds: 0),
        TimerPreset(id: "steak-sear", name: "Steak sear", minutes: 3, seconds: 0),
        TimerPreset(id: "garlic-saute", name: "Garlic sauté", minutes: 1, seconds: 30),
        TimerPreset(id: "tea", name: "Steep tea", minutes: 4, seconds: 0)
    ]
}
