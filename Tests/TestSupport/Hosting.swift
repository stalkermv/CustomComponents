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
        window.orderBack(nil)
    }

    /// Makes the window the key window, as it must be for SwiftUI to act on mouse events.
    package func makeKey() {
        window.makeKeyAndOrderFront(nil)
    }

    deinit {
        MainActor.assumeIsolated { window.close() }
    }

    /// Sends a left-mouse event at a point of the window's content, measured from its lower left corner.
    package func mouse(_ type: NSEvent.EventType, at point: CGPoint) {
        guard let event = NSEvent.mouseEvent(
            with: type,
            location: point,
            modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime,
            windowNumber: window.windowNumber,
            context: nil,
            eventNumber: 0,
            clickCount: 1,
            pressure: type == .leftMouseUp ? 0 : 1
        ) else { return }
        window.sendEvent(event)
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
