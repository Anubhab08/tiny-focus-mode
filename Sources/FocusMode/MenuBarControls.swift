import SwiftUI

struct MenuBarControls: View {
    @ObservedObject var timer: TimerViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.title2)
                    .foregroundStyle(Color.accentColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Focus Mode")
                        .font(.headline)
                    Text("45-minute deep work")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            HStack {
                statusLabel
                    .font(.system(size: 32, weight: .light, design: .rounded))
                    .monospacedDigit()
                Spacer()
                statusIcon
            }

            if timer.phase == .running {
                ProgressView(value: timer.progress)
                    .tint(.accentColor)
            }

            HStack(spacing: 8) {
                Button("Start") {
                    timer.start()
                }
                .disabled(timer.phase != .idle)
                .keyboardShortcut(.defaultAction)

                Button("Reset") {
                    timer.reset()
                }

                Spacer()

                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
            }
        }
        .padding()
        .frame(width: 260)
    }

    @ViewBuilder
    private var statusLabel: some View {
        switch timer.phase {
        case .idle:
            Text("Ready")
                .foregroundStyle(.secondary)
        case .running:
            Text("\(timer.displayMinutes)")
                .foregroundStyle(.primary)
        case .blinking:
            Text("Done")
                .foregroundStyle(.orange)
        }
    }

    @ViewBuilder
    private var statusIcon: some View {
        switch timer.phase {
        case .idle:
            Circle()
                .fill(.white.opacity(0.8))
                .frame(width: 12, height: 12)
        case .running:
            Circle()
                .fill(.white)
                .frame(width: 12, height: 12)
        case .blinking:
            Circle()
                .fill(.orange)
                .frame(width: 12, height: 12)
                .opacity(timer.dotVisible ? 1 : 0.2)
        }
    }
}
