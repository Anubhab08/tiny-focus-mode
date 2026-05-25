import Foundation

enum MicroCopy {
    static let startMessages = [
        "Lock in.",
        "Airplane mode for your brain.",
        "One block. One thing.",
        "Deep work starts now.",
    ]

    static let finishMessages = [
        "You showed up.",
        "That counted.",
        "Well earned.",
        "Focus block complete.",
        "Nice work — take a breath.",
    ]

    static func randomStart() -> String {
        startMessages.randomElement() ?? startMessages[0]
    }

    static func randomFinish() -> String {
        finishMessages.randomElement() ?? finishMessages[0]
    }
}
