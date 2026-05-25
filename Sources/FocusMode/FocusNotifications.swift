import Foundation
import UserNotifications

@MainActor
enum FocusNotifications {
    private static let center = UNUserNotificationCenter.current()
    private static var milestoneMinutesSent = Set<Int>()

    static func requestPermission() {
        center.requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func resetMilestones() {
        milestoneMinutesSent.removeAll()
    }

    static func notifySessionStarted(minutes: Int, message: String) {
        deliver(
            identifier: "focus.start",
            title: "Tiny focus mode",
            body: "\(message) · \(minutes) minutes"
        )
    }

    static func notifyMilestone(minutesLeft: Int) {
        guard milestoneMinutesSent.insert(minutesLeft).inserted else { return }
        let body: String
        switch minutesLeft {
        case 30:
            body = "Halfway there — 30 minutes left"
        case 15:
            body = "15 minutes left — stay with it"
        case 5:
            body = "5 minutes — finish strong"
        default:
            body = "\(minutesLeft) minutes left"
        }
        deliver(identifier: "focus.milestone.\(minutesLeft)", title: "Tiny focus mode", body: body)
    }

    static func notifySessionComplete(message: String, sessionsToday: Int) {
        deliver(
            identifier: "focus.complete",
            title: "Session complete",
            body: "\(message) · \(sessionsToday) today"
        )
    }

    private static func deliver(identifier: String, title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: nil
        )
        center.add(request)
    }
}
