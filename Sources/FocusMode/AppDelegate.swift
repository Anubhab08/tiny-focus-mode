import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var notchWindowController: NotchWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        let timer = TimerViewModel.shared
        let controller = NotchWindowController(timer: timer)
        notchWindowController = controller
        controller.showWindow(nil)
        controller.repositionBesideNotch()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenParametersChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    @objc private func screenParametersChanged() {
        notchWindowController?.repositionBesideNotch()
    }
}
