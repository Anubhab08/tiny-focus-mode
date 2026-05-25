import Foundation

struct FocusDurationOption: Identifiable, Equatable {
    let id: Int
    let minutes: Int
    let label: String

    var seconds: TimeInterval { TimeInterval(minutes * 60) }

    static let all: [FocusDurationOption] = [
        FocusDurationOption(id: 25, minutes: 25, label: "Quick sprint (25 min)"),
        FocusDurationOption(id: 45, minutes: 45, label: "Deep work (45 min)"),
        FocusDurationOption(id: 90, minutes: 90, label: "Long block (90 min)"),
    ]

    static let defaultOption = all[1]
}
