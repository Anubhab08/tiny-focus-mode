import SwiftUI

@main
struct FocusModeApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @ObservedObject private var timer = TimerViewModel.shared

    var body: some Scene {
        MenuBarExtra("Focus Mode", systemImage: menuBarIcon) {
            MenuBarControls(timer: timer)
        }
        .menuBarExtraStyle(.window)
    }

    private var menuBarIcon: String {
        switch timer.phase {
        case .idle:
            return "brain.head.profile"
        case .running:
            return "brain.head.profile.fill"
        case .blinking:
            return "bell.fill"
        }
    }
}
