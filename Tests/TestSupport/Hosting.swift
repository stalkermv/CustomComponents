#if os(macOS)
import AppKit
import SwiftUI

/// Keeps a view in an offscreen window so that it renders and updates.
@MainActor
package final class Hosting {
    private let window: NSWindow

    package init(_ view: some View) {
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 320, height: 120),
            styleMask: [.titled],
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: view)
        window.layoutIfNeeded()
    }
}

/// Suspends until the condition holds, letting SwiftUI process updates.
@MainActor
package func eventually(_ condition: () -> Bool) async -> Bool {
    for _ in 0..<200 {
        if condition() { return true }
        try? await Task.sleep(for: .milliseconds(10))
    }
    return condition()
}
#endif
