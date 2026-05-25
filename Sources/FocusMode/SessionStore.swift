import Foundation

struct FocusSession: Codable {
    let completedAt: Date
    let durationSeconds: Int
    let completed: Bool
}

@MainActor
final class SessionStore: ObservableObject {
    static let shared = SessionStore()

    @Published private(set) var sessions: [FocusSession] = []

    private let storageKey = "focusMode.sessions"

    init() {
        load()
    }

    var sessionsCompletedToday: Int {
        sessions.filter { $0.completed && Calendar.current.isDateInToday($0.completedAt) }.count
    }

    var focusSecondsThisWeek: Int {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return sessions
            .filter { $0.completed && $0.completedAt >= weekAgo }
            .reduce(0) { $0 + $1.durationSeconds }
    }

    var currentStreak: Int {
        var streak = 0
        var day = Calendar.current.startOfDay(for: Date())
        while true {
            let hadSession = sessions.contains { session in
                session.completed && Calendar.current.isDate(session.completedAt, inSameDayAs: day)
            }
            guard hadSession else { break }
            streak += 1
            guard let previous = Calendar.current.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return streak
    }

    var weekSummary: String {
        let total = focusSecondsThisWeek
        if total == 0 { return "No focus time this week yet" }
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m focused this week"
        }
        return "\(minutes)m focused this week"
    }

    func recordCompletedSession(durationSeconds: Int) {
        sessions.append(FocusSession(
            completedAt: Date(),
            durationSeconds: durationSeconds,
            completed: true
        ))
        trimAndSave()
    }

    private func trimAndSave() {
        let cutoff = Calendar.current.date(byAdding: .day, value: -90, to: Date()) ?? Date()
        sessions = sessions.filter { $0.completedAt >= cutoff }
        save()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([FocusSession].self, from: data) else {
            return
        }
        sessions = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(sessions) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}
