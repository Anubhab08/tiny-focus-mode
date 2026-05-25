import SwiftUI

@main
struct FocusModeApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    // NSStatusItem lives in AppDelegate; no SwiftUI scenes needed.
    var body: some Scene {
        MenuBarExtra(isInserted: .constant(false)) {
            EmptyView()
        } label: {
            EmptyView()
        }
    }
}
