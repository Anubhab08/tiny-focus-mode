import AppKit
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

    @Published private(set) var phase: FocusPhase = .idle
    @Published private(set) var remaining: TimeInterval = FocusDurationOption.defaultOption.seconds
    @Published private(set) var dotVisible = true
    @Published var selectedDuration: FocusDurationOption = .defaultOption
    @Published private(set) var lastFinishMessage: String?

    private var sessionDuration: TimeInterval = FocusDurationOption.defaultOption.seconds
    private var endDate: Date?
    private var countdownTicker: AnyCancellable?
    private var blinkTicker: AnyCancellable?
    private var blinkEndTask: Task<Void, Never>?

    private let sessions = SessionStore.shared

    var displayMinutes: Int {
        guard phase == .running else { return selectedDuration.minutes }
        if remaining <= 0 { return 0 }
        return Int(ceil(remaining / 60))
    }

    var progressPercent: Int {
        guard sessionDuration > 0 else { return 0 }
        let elapsed = sessionDuration - remaining
        return min(100, max(0, Int((elapsed / sessionDuration) * 100)))
    }

    var endTimeText: String? {
        guard let endDate, phase == .running else { return nil }
        return endDate.formatted(date: .omitted, time: .shortened)
    }

    func start() {
        guard phase == .idle else { return }
        sessionDuration = selectedDuration.seconds
        remaining = sessionDuration
        endDate = Date().addingTimeInterval(remaining)
        phase = .running
        lastFinishMessage = nil
        FocusNotifications.resetMilestones()
        FocusNotifications.notifySessionStarted(
            minutes: selectedDuration.minutes,
            message: MicroCopy.randomStart()
        )
        startCountdownTicker()
    }

    func start(with duration: FocusDurationOption) {
        selectedDuration = duration
        start()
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
        remaining = selectedDuration.seconds
        dotVisible = true
        phase = .idle
        FocusNotifications.resetMilestones()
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
        checkMilestones()
        if remaining <= 0 {
            remaining = 0
            endDate = nil
            stopCountdownTicker()
            beginBlinking()
        }
    }

    private func checkMilestones() {
        let minutesLeft = Int(ceil(remaining / 60))
        if [30, 15, 5].contains(minutesLeft) {
            FocusNotifications.notifyMilestone(minutesLeft: minutesLeft)
        }
    }

    private func beginBlinking() {
        let message = MicroCopy.randomFinish()
        lastFinishMessage = message
        sessions.recordCompletedSession(durationSeconds: Int(sessionDuration))
        objectWillChange.send()

        FocusNotifications.notifySessionComplete(
            message: message,
            sessionsToday: sessions.sessionsCompletedToday
        )

        NSHapticFeedbackManager.defaultPerformer.perform(
            .levelChange,
            performanceTime: .default
        )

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
        remaining = selectedDuration.seconds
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
