import AppKit
import Combine

@MainActor
final class StatusBarController: NSObject {
    private let timer: TimerViewModel
    private let sessions = SessionStore.shared
    private let statusItem: NSStatusItem
    private var cancellables = Set<AnyCancellable>()
    private var celebrationTask: Task<Void, Never>?
    private var isShowingCelebration = false

    init(timer: TimerViewModel) {
        self.timer = timer
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        super.init()

        guard let button = statusItem.button else { return }
        button.target = self
        button.action = #selector(statusItemClicked(_:))
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])

        timer.$phase
            .combineLatest(timer.$remaining, timer.$dotVisible, timer.$selectedDuration)
            .receive(on: RunLoop.main)
            .sink { [weak self] phase, _, _, _ in
                if phase == .blinking {
                    self?.flashCelebration()
                } else {
                    self?.isShowingCelebration = false
                    self?.celebrationTask?.cancel()
                }
                self?.updateAppearance()
            }
            .store(in: &cancellables)

        sessions.$sessions
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                // Menu rebuilds on next right-click
                _ = self
            }
            .store(in: &cancellables)

        updateAppearance()
    }

    @objc private func statusItemClicked(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else { return }

        if event.type == .rightMouseUp || event.type == .rightMouseDown {
            showContextMenu()
            return
        }

        timer.handleTap()
    }

    private func showContextMenu() {
        let menu = NSMenu()

        let header = NSMenuItem(title: "Tiny focus mode", action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)

        menu.addItem(.separator())

        let stats = NSMenuItem(title: sessions.weekSummary, action: nil, keyEquivalent: "")
        stats.isEnabled = false
        menu.addItem(stats)

        let today = NSMenuItem(
            title: "Today: \(sessions.sessionsCompletedToday) session\(sessions.sessionsCompletedToday == 1 ? "" : "s")",
            action: nil,
            keyEquivalent: ""
        )
        today.isEnabled = false
        menu.addItem(today)

        if sessions.currentStreak > 0 {
            let streak = NSMenuItem(
                title: "Streak: \(sessions.currentStreak) day\(sessions.currentStreak == 1 ? "" : "s")",
                action: nil,
                keyEquivalent: ""
            )
            streak.isEnabled = false
            menu.addItem(streak)
        }

        menu.addItem(.separator())

        let durationMenu = NSMenu()
        for option in FocusDurationOption.all {
            let item = NSMenuItem(
                title: option.label,
                action: #selector(selectDuration(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.tag = option.minutes
            item.state = (timer.selectedDuration == option) ? .on : .off
            item.isEnabled = timer.phase == .idle
            durationMenu.addItem(item)
        }

        let durationItem = NSMenuItem(title: "Duration", action: nil, keyEquivalent: "")
        durationItem.submenu = durationMenu
        menu.addItem(durationItem)

        if timer.phase == .idle {
            let start = NSMenuItem(
                title: "Start \(timer.selectedDuration.minutes)-min focus",
                action: #selector(startFromMenu),
                keyEquivalent: "s"
            )
            start.target = self
            menu.addItem(start)
        } else if timer.phase == .running {
            let cancel = NSMenuItem(title: "Cancel session", action: #selector(cancelSession), keyEquivalent: "")
            cancel.target = self
            menu.addItem(cancel)
        }

        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: "Quit Tiny focus mode",
            action: #selector(quitApp),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        guard let button = statusItem.button else { return }
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.height + 4), in: button)
    }

    @objc private func selectDuration(_ sender: NSMenuItem) {
        guard timer.phase == .idle,
              let option = FocusDurationOption.all.first(where: { $0.minutes == sender.tag }) else { return }
        timer.selectedDuration = option
    }

    @objc private func startFromMenu() {
        timer.start()
    }

    @objc private func cancelSession() {
        timer.reset()
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    private func flashCelebration() {
        guard !isShowingCelebration else { return }
        isShowingCelebration = true
        celebrationTask?.cancel()
        guard let button = statusItem.button else { return }

        button.title = " ✓"
        button.image = NSImage(systemSymbolName: "checkmark.circle.fill", accessibilityDescription: "Complete")
        button.image?.isTemplate = true
        button.alphaValue = 1

        celebrationTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            isShowingCelebration = false
            updateAppearance()
        }
    }

    private func updateAppearance() {
        guard let button = statusItem.button else { return }
        if isShowingCelebration { return }

        let symbolName: String
        switch timer.phase {
        case .idle:
            symbolName = "brain.head.profile"
            button.title = ""
        case .running:
            symbolName = "brain.head.profile.fill"
            button.title = " \(timer.displayMinutes)"
        case .blinking:
            symbolName = "bell.fill"
            button.title = ""
        }

        button.image = NSImage(
            systemSymbolName: symbolName,
            accessibilityDescription: "Tiny focus mode"
        )
        button.image?.isTemplate = true

        if timer.phase == .blinking {
            button.alphaValue = timer.dotVisible ? 1 : 0.35
        } else {
            button.alphaValue = 1
        }

        button.toolTip = tooltip
    }

    private var tooltip: String {
        switch timer.phase {
        case .idle:
            let streak = sessions.currentStreak
            var text = "Click to start · \(timer.selectedDuration.minutes) min deep work"
            if streak > 0 {
                text += " · \(streak)-day streak"
            }
            return text
        case .running:
            var parts = [
                "\(timer.displayMinutes) min left",
                "\(timer.progressPercent)% done",
            ]
            if let end = timer.endTimeText {
                parts.append("ends \(end)")
            }
            parts.append("click to cancel")
            return parts.joined(separator: " · ")
        case .blinking:
            return timer.lastFinishMessage ?? "Session complete"
        }
    }
}
