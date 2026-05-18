import SwiftUI

struct NotchTimerView: View {
    @ObservedObject var timer: TimerViewModel

    var body: some View {
        HStack(spacing: timer.phase == .running ? 6 : 0) {
            Circle()
                .fill(dotColor)
                .frame(width: 8, height: 8)
                .opacity(dotOpacity)

            if timer.phase == .running {
                Text("\(timer.displayMinutes)")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)
            }
        }
        .padding(.horizontal, timer.phase == .running ? 10 : 8)
        .padding(.vertical, 8)
        .background {
            Capsule()
                .fill(.black.opacity(0.78))
                .overlay {
                    Capsule()
                        .strokeBorder(.white.opacity(0.12), lineWidth: 0.5)
                }
        }
        .fixedSize()
        .contentShape(Capsule())
        .onTapGesture {
            timer.handleTap()
        }
        .help(helpText)
        .animation(.easeInOut(duration: 0.15), value: timer.phase)
        .animation(.easeInOut(duration: 0.15), value: timer.displayMinutes)
    }

    private var dotColor: Color {
        switch timer.phase {
        case .idle, .running:
            return .white
        case .blinking:
            return .orange
        }
    }

    private var dotOpacity: Double {
        if timer.phase == .blinking {
            return timer.dotVisible ? 1 : 0.2
        }
        return 1
    }

    private var helpText: String {
        switch timer.phase {
        case .idle:
            return "Tap to start 45-minute focus"
        case .running:
            return "Tap to cancel and return to start"
        case .blinking:
            return "Session complete"
        }
    }
}
