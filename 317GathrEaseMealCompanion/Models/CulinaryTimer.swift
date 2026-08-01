import Foundation

struct CulinaryTimer: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var durationSeconds: Int
    var remainingSeconds: Int
    var isRunning: Bool
    var lastTick: Date?

    init(
        id: UUID = UUID(),
        name: String,
        durationSeconds: Int,
        remainingSeconds: Int? = nil,
        isRunning: Bool = false,
        lastTick: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.durationSeconds = durationSeconds
        self.remainingSeconds = remainingSeconds ?? durationSeconds
        self.isRunning = isRunning
        self.lastTick = lastTick
    }
}
