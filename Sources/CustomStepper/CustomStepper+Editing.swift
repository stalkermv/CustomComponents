#if !os(tvOS)
import SwiftUI

/// Reports the start and the end of a press on a stepper button.
///
/// The end arrives from the gesture, or from its state resetting when something
/// else takes the touch over or the button stops being active, so a press that
/// is cancelled cannot stay open.
private struct StepperPressTracker: ViewModifier {
    @GestureState private var isPressed = false
    @State private var isCounted = false
    let isActive: Bool
    let report: (Bool) -> Void

    func body(content: Content) -> some View {
        content
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .updating($isPressed) { _, state, _ in state = true }
                    .onChanged { _ in begin() }
                    .onEnded { _ in end() },
                isEnabled: isActive
            )
            .onChange(of: isPressed) { _, pressed in
                if pressed == false { end() }
            }
            .onDisappear { end() }
    }

    private func begin() {
        guard isCounted == false else { return }
        isCounted = true
        report(true)
    }

    private func end() {
        guard isCounted else { return }
        isCounted = false
        report(false)
    }
}

extension View {
    /// Calls `report` with `true` when a press on this stepper button begins and with `false`
    /// when it ends. A button that has nothing to do reports nothing.
    func reportingStepperPresses(isActive: Bool, _ report: @escaping (Bool) -> Void) -> some View {
        modifier(StepperPressTracker(isActive: isActive, report: report))
    }
}

#endif
