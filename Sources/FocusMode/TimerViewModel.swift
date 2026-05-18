import Combine
import Foundation

enum FocusPhase {
    case idle
    case running
    case blinking
}

@MainActor
final class TimerViewModel: ObservableObject {
    static let shared = TimerViewModel()

    static let focusDuration: TimeInterval = 45 * 60

    @Published private(set) var phase: FocusPhase = .idle
    @Published private(set) var remaining: TimeInterval = focusDuration
    @Published private(set) var dotVisible = true

    private var endDate: Date?
    private var countdownTicker: AnyCancellable?
    private var blinkTicker: AnyCancellable?
    private var blinkEndTask: Task<Void, Never>?

    var displayMinutes: Int {
        guard phase == .running else { return 45 }
        if remaining <= 0 { return 0 }
        return Int(ceil(remaining / 60))
    }

    var progress: Double {
        let elapsed = Self.focusDuration - remaining
        return min(1, max(0, elapsed / Self.focusDuration))
    }

    func start() {
        guard phase == .idle else { return }
        remaining = Self.focusDuration
        endDate = Date().addingTimeInterval(remaining)
        phase = .running
        startCountdownTicker()
    }

    func handleTap() {
        switch phase {
        case .idle:
            start()
        case .running:
            reset()
        case .blinking:
            break
        }
    }

    func reset() {
        blinkEndTask?.cancel()
        blinkEndTask = nil
        stopCountdownTicker()
        stopBlinkTicker()
        endDate = nil
        remaining = Self.focusDuration
        dotVisible = true
        phase = .idle
    }

    private func startCountdownTicker() {
        countdownTicker?.cancel()
        countdownTicker = Timer.publish(every: 0.25, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func stopCountdownTicker() {
        countdownTicker?.cancel()
        countdownTicker = nil
    }

    private func tick() {
        syncRemainingFromEndDate()
        if remaining <= 0 {
            remaining = 0
            endDate = nil
            stopCountdownTicker()
            beginBlinking()
        }
    }

    private func beginBlinking() {
        phase = .blinking
        dotVisible = true

        blinkTicker?.cancel()
        blinkTicker = Timer.publish(every: 0.5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, self.phase == .blinking else { return }
                self.dotVisible.toggle()
            }

        blinkEndTask?.cancel()
        blinkEndTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            self?.returnToIdle()
        }
    }

    private func returnToIdle() {
        stopBlinkTicker()
        blinkEndTask = nil
        endDate = nil
        remaining = Self.focusDuration
        dotVisible = true
        phase = .idle
    }

    private func stopBlinkTicker() {
        blinkTicker?.cancel()
        blinkTicker = nil
    }

    private func syncRemainingFromEndDate() {
        guard let endDate else { return }
        remaining = max(0, endDate.timeIntervalSinceNow)
    }
}
