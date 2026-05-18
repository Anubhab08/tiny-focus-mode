import AppKit
import Combine
import SwiftUI

final class NotchWindowController: NSWindowController {
    private let timer: TimerViewModel
    private var cancellables = Set<AnyCancellable>()

    init(timer: TimerViewModel) {
        self.timer = timer

        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 28, height: 28),
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false
        )

        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isMovable = false
        panel.hidesOnDeactivate = false
        panel.titlebarAppearsTransparent = true

        super.init(window: panel)

        let view = NSHostingView(rootView: NotchTimerView(timer: timer))
        panel.contentView = view

        timer.$phase
            .combineLatest(timer.$remaining, timer.$dotVisible)
            .receive(on: RunLoop.main)
            .sink { [weak self] _, _, _ in
                self?.fitWindowToContent()
            }
            .store(in: &cancellables)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func repositionBesideNotch() {
        fitWindowToContent()
    }

    private func fitWindowToContent() {
        guard let panel = window,
              let contentView = panel.contentView,
              let screen = NSScreen.main else { return }

        contentView.layoutSubtreeIfNeeded()
        let fittingSize = contentView.fittingSize
        let size = NSSize(
            width: max(28, fittingSize.width),
            height: max(28, fittingSize.height)
        )

        let screenFrame = screen.frame
        let notchWidth = estimatedNotchWidth(for: screen)
        let centerX = screenFrame.midX
        let x = centerX + notchWidth / 2 + 10
        let menuBarHeight = screenFrame.maxY - screen.visibleFrame.maxY
        let y = screenFrame.maxY - menuBarHeight + (menuBarHeight - size.height) / 2 - 1

        panel.setFrame(
            NSRect(x: x, y: y, width: size.width, height: size.height),
            display: true
        )
    }

    private func estimatedNotchWidth(for screen: NSScreen) -> CGFloat {
        if screen.safeAreaInsets.top > 0 {
            let width = screen.frame.width
            if width > 3000 { return 220 }
            if width > 2500 { return 200 }
            return 180
        }
        return 0
    }
}
